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
      token,
      send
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

test_that("new_stream() opens an event stream on its first message", {
  conn <- fake_conn()
  stream <- new_stream(
    conn
  )

  stream$send(
    list(
      jsonrpc = "2.0",
      method = "notifications/progress"
    )
  )

  expect_identical(
    mget(
      c(
        "status",
        "headers",
        "sent"
      ),
      conn
    ),
    list(
      status = 200L,
      headers = list(
        "Content-Type" = "text/event-stream",
        "Cache-Control" = "no-cache"
      ),
      sent = 'data: {"jsonrpc":"2.0","method":"notifications/progress"}\n\n'
    )
  )
})

test_that("send_reply() sends the answer as the last event of an open stream", {
  conn <- fake_conn()
  stream <- new_stream(
    conn
  )
  stream$send(
    "first"
  )

  send_reply(
    conn,
    http_reply(
      list(
        jsonrpc = "2.0",
        id = 1,
        result = empty_object()
      )
    ),
    stream
  )
  stream$send(
    "late"
  )

  expect_identical(
    conn$sent,
    c(
      'data: "first"\n\n',
      'data: {"jsonrpc":"2.0","id":1,"result":{}}\n\n'
    )
  )
  expect_true(
    conn$closed
  )
})

test_that("http_handler() hands the stream of the request to the front", {
  local_mocked_bindings(
    front_respond = function(
      text,
      front,
      peer
    ) {
      peer$send(
        "event"
      )
      rpc_response(
        1,
        list(
          result = empty_object()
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

  expect_identical(
    conn$sent,
    c(
      'data: "event"\n\n',
      'data: {"jsonrpc":"2.0","id":1,"result":{}}\n\n'
    )
  )
})
