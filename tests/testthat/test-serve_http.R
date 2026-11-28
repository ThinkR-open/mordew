test_that("http_handler() answers the requests nanonext receives", {
  conn <- fake_conn()

  http_handler(
    new_front(),
    NULL
  )(
    conn,
    nano_request()
  )

  expect_identical(
    mget(
      c(
        "status",
        "headers",
        "sent",
        "closed"
      ),
      conn
    ),
    list(
      status = 200L,
      headers = list(
        "Content-Type" = "application/json"
      ),
      sent = '{"jsonrpc":"2.0","id":1,"result":{}}',
      closed = TRUE
    )
  )
})

test_that("http_handler() reads the headers nanonext receives, whatever their case", {
  conn <- fake_conn()

  http_handler(
    new_front(),
    NULL
  )(
    conn,
    nano_request(
      headers = c(
        Origin = "https://example.com"
      )
    )
  )

  expect_identical(
    c(
      conn$status,
      conn$sent
    ),
    c(
      403L,
      ""
    )
  )
})

test_that("http_handler() reads the path without its query string", {
  conn <- fake_conn()

  http_handler(
    new_front(),
    NULL
  )(
    conn,
    nano_request(
      "",
      method = "GET",
      uri = "/health?probe=1"
    )
  )

  expect_identical(
    conn$status,
    200L
  )
})

test_that("http_handler() answers a reply that comes later, once it comes", {
  local_mocked_bindings(
    handle_http = function(
      request,
      front,
      token
    ) {
      promises::promise_resolve(
        http_response(
          200L,
          body = "later"
        )
      )
    }
  )
  conn <- fake_conn()

  http_handler(
    new_front(),
    NULL
  )(
    conn,
    nano_request()
  )
  sent_before <- conn$sent
  while (!conn$closed) {
    later::run_now(
      0.1
    )
  }

  expect_identical(
    sent_before,
    character()
  )
  expect_identical(
    conn$sent,
    "later"
  )
})

test_that("serve_http() serves the front with nanonext on the host and port", {
  local_mocked_bindings(
    http_server = function(
      url,
      handlers
    ) {
      list(
        serve = function() {
          conn <- fake_conn()
          handlers[[1]]$on_request(
            conn,
            nano_request()
          )
          list(
            url = url,
            path = handlers[[1]]$path,
            method = handlers[[1]]$method,
            prefix = handlers[[1]]$prefix,
            status = conn$status
          )
        }
      )
    },
    handler_stream = function(
      path,
      on_request,
      method,
      prefix
    ) {
      list(
        path = path,
        on_request = on_request,
        method = method,
        prefix = prefix
      )
    },
    .package = "nanonext"
  )

  expect_identical(
    serve_http(
      "127.0.0.1",
      8000,
      new_front(),
      NULL
    ),
    list(
      url = "http://127.0.0.1:8000",
      path = "/",
      method = "*",
      prefix = TRUE,
      status = 200L
    )
  )
  expect_identical(
    serve_http(
      "127.0.0.1",
      8000,
      new_front(),
      "s3cret"
    )$status,
    401L
  )
})

test_that("http_url() puts an IPv6 host between brackets", {
  expect_identical(
    c(
      http_url(
        "::1",
        8000
      ),
      http_url(
        "localhost",
        8000
      )
    ),
    c(
      "http://[::1]:8000",
      "http://localhost:8000"
    )
  )
})
