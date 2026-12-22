test_that("sandbox_policy() gives a page without @mcpCsp the restrictive policy of the specification", {
  expect_identical(
    sandbox_policy(
      NULL
    ),
    paste(
      "default-src 'none'",
      "script-src 'self' 'unsafe-inline'",
      "style-src 'self' 'unsafe-inline'",
      "img-src 'self' data:",
      "media-src 'self' data:",
      "font-src 'none'",
      "connect-src 'none'",
      "frame-src 'none'",
      "object-src 'none'",
      "base-uri 'self'",
      sep = "; "
    )
  )
})

test_that("sandbox_policy() allows the domains of each kind of @mcpCsp, and no other", {
  expect_identical(
    sandbox_policy(
      list(
        connectDomains = list(
          "https://api.example.com"
        ),
        resourceDomains = list(
          "https://cdn.example.com",
          "https://tiles.example.com"
        ),
        frameDomains = list(
          "https://player.example.com"
        ),
        baseUriDomains = list(
          "https://base.example.com"
        )
      )
    ),
    paste(
      "default-src 'none'",
      "script-src 'self' 'unsafe-inline' https://cdn.example.com https://tiles.example.com",
      "style-src 'self' 'unsafe-inline' https://cdn.example.com https://tiles.example.com",
      "img-src 'self' data: https://cdn.example.com https://tiles.example.com",
      "media-src 'self' data: https://cdn.example.com https://tiles.example.com",
      "font-src https://cdn.example.com https://tiles.example.com",
      "connect-src https://api.example.com",
      "frame-src https://player.example.com",
      "object-src 'none'",
      "base-uri https://base.example.com",
      sep = "; "
    )
  )
})

test_that("preview_relay() sends a request of the development client to the server, and its response back", {
  local_mocked_bindings(
    client_request = function(
      client,
      method,
      params
    ) {
      list(
        jsonrpc = "2.0",
        id = 7L,
        result = list(
          client = client,
          method = method,
          params = params
        )
      )
    }
  )

  reply <- preview_relay(
    "connection",
    "http://127.0.0.1:8100"
  )(
    nano_request(
      '{"method":"tools/call","params":{"name":"summarise_runs","arguments":{}}}',
      headers = c(
        Origin = "http://127.0.0.1:8100"
      ),
      uri = "/rpc"
    )
  )

  expect_identical(
    reply[c(
      "status",
      "headers"
    )],
    list(
      status = 200L,
      headers = c(
        "Content-Type" = "application/json"
      )
    )
  )
  expect_identical(
    as.character(
      reply$body
    ),
    '{"jsonrpc":"2.0","id":7,"result":{"client":"connection","method":"tools/call","params":{"name":"summarise_runs","arguments":{}}}}'
  )
})

test_that("preview_relay() answers the error of a server that fails as a JSON-RPC error", {
  local_mocked_bindings(
    client_request = function(
      client,
      method,
      params
    ) {
      stop(
        "The server did not answer tools/list within 90 seconds."
      )
    }
  )

  reply <- preview_relay(
    "connection",
    "http://127.0.0.1:8100"
  )(
    nano_request(
      '{"method":"tools/list"}',
      headers = c(
        Origin = "http://127.0.0.1:8100"
      ),
      uri = "/rpc"
    )
  )

  expect_identical(
    as.character(
      reply$body
    ),
    '{"jsonrpc":"2.0","id":null,"error":{"code":-32603,"message":"The server did not answer tools/list within 90 seconds."}}'
  )
})

test_that("preview_relay() refuses a request that does not come from the development client", {
  local_mocked_bindings(
    client_request = function(
      client,
      method,
      params
    ) {
      stop(
        "The server was called."
      )
    }
  )
  relay <- preview_relay(
    "connection",
    "http://127.0.0.1:8100"
  )

  for (headers in list(
    c(
      Origin = "http://127.0.0.1:8101"
    ),
    c(
      Origin = "null"
    ),
    c(
      Accept = "*/*"
    )
  )) {
    reply <- relay(
      nano_request(
        '{"method":"tools/list"}',
        headers = headers,
        uri = "/rpc"
      )
    )

    expect_identical(
      reply$status,
      403L
    )
    expect_identical(
      as.character(
        reply$body
      ),
      '{"jsonrpc":"2.0","id":null,"error":{"code":-32600,"message":"Open the development client at http://127.0.0.1:8100."}}'
    )
  }
})

test_that("preview_sandbox() serves the sandbox under the policy of the page it will show", {
  asked <- NULL
  local_mocked_bindings(
    client_request = function(
      client,
      method,
      params
    ) {
      asked <<- list(
        client,
        method,
        params
      )
      list(
        result = list(
          contents = list(
            list(
              uri = params$uri,
              "_meta" = list(
                ui = list(
                  csp = list(
                    resourceDomains = list(
                      "https://cdn.example.com"
                    )
                  )
                )
              )
            )
          )
        )
      )
    }
  )

  reply <- preview_sandbox(
    "connection"
  )(
    nano_request(
      method = "GET",
      uri = "/?uri=ui%3A%2F%2Frunlog%2Fyear_chart"
    )
  )

  expect_identical(
    asked,
    list(
      "connection",
      "resources/read",
      list(
        uri = "ui://runlog/year_chart"
      )
    )
  )
  expect_identical(
    reply$status,
    200L
  )
  expect_identical(
    reply$headers,
    c(
      "Content-Type" = "text/html; charset=utf-8",
      "Content-Security-Policy" = sandbox_policy(
        list(
          resourceDomains = list(
            "https://cdn.example.com"
          )
        )
      )
    )
  )
  expect_match(
    reply$body,
    "ui/notifications/sandbox-proxy-ready",
    fixed = TRUE
  )
})

test_that("preview_sandbox() keeps the restrictive policy for a page the server does not give", {
  local_mocked_bindings(
    client_request = function(
      client,
      method,
      params
    ) {
      list(
        error = list(
          code = -32002,
          message = "Resource not found"
        )
      )
    }
  )

  expect_identical(
    preview_sandbox(
      "connection"
    )(
      nano_request(
        method = "GET",
        uri = "/"
      )
    )$headers[["Content-Security-Policy"]],
    sandbox_policy(
      NULL
    )
  )
})

test_that("preview_apps() serves the development client and its sandbox on two ports, over the development server", {
  path <- withr::local_tempdir()
  writeLines(
    "Package: runlog",
    file.path(
      path,
      "DESCRIPTION"
    )
  )
  seen <- new.env()
  withr::local_options(
    browser = function(url) {
      seen$opened <- url
    }
  )
  local_mocked_bindings(
    start_server = function(...) {
      seen$started <- list(
        ...
      )
      "connection"
    },
    client_stop = function(client) {
      seen$stopped <- client
    }
  )
  local_mocked_bindings(
    http_server = function(
      url,
      handlers
    ) {
      list(
        start = function() {
          seen$sandbox <- list(
            url = url,
            handlers = handlers
          )
        },
        close = function() {
          seen$closed <- url
        },
        serve = function() {
          later::run_now()
          list(
            url = url,
            handlers = handlers
          )
        }
      )
    },
    handler = function(
      path,
      callback,
      method = "GET"
    ) {
      list(
        path = path,
        method = method,
        callback = class(
          callback
        )
      )
    },
    handler_file = function(
      path,
      file
    ) {
      list(
        path = path,
        file = basename(
          file
        )
      )
    },
    .package = "nanonext"
  )

  expect_message(
    client <- preview_apps(
      8100,
      path,
      timeout = 30,
      open = TRUE
    ),
    "The development client for MCP Apps is at http://127.0.0.1:8100",
    fixed = TRUE
  )

  expect_identical(
    seen$started,
    list(
      "runlog",
      normalizePath(
        path
      ),
      30,
      apps = TRUE
    )
  )
  expect_identical(
    client,
    list(
      url = "http://127.0.0.1:8100",
      handlers = list(
        list(
          path = "/",
          file = "client.html"
        ),
        list(
          path = "/rpc",
          method = "POST",
          callback = "function"
        )
      )
    )
  )
  expect_identical(
    seen$sandbox,
    list(
      url = "http://127.0.0.1:8101",
      handlers = list(
        path = "/",
        method = "GET",
        callback = "function"
      )
    )
  )
  expect_identical(
    mget(
      c(
        "opened",
        "closed",
        "stopped"
      ),
      seen
    ),
    list(
      opened = "http://127.0.0.1:8100",
      closed = "http://127.0.0.1:8101",
      stopped = "connection"
    )
  )
})

test_that("preview_apps() opens no browser when it is asked not to", {
  path <- withr::local_tempdir()
  writeLines(
    "Package: runlog",
    file.path(
      path,
      "DESCRIPTION"
    )
  )
  withr::local_options(
    browser = function(url) {
      stop(
        "The browser was opened."
      )
    }
  )
  local_mocked_bindings(
    start_server = function(...) {
      "connection"
    },
    client_stop = function(client) {
      NULL
    }
  )
  local_mocked_bindings(
    http_server = function(
      url,
      handlers
    ) {
      list(
        start = function() {
          NULL
        },
        close = function() {
          NULL
        },
        serve = function() {
          later::run_now()
          url
        }
      )
    },
    .package = "nanonext"
  )

  expect_message(
    expect_identical(
      preview_apps(
        8100,
        path,
        open = FALSE
      ),
      "http://127.0.0.1:8100"
    ),
    "8100"
  )
})
