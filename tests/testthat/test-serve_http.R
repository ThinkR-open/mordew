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
        Connection = "close",
        "Content-Type" = "application/json"
      ),
      sent = '{"jsonrpc":"2.0","id":1,"result":{}}',
      closed = TRUE
    )
  )
})

test_that("http_handler() answers 500 to a request it cannot read, and logs the error", {
  conn <- fake_conn()
  request <- nano_request()
  request$body <- as.raw(
    c(
      0,
      1
    )
  )

  expect_message(
    http_handler(
      new_front(),
      NULL
    )(
      conn,
      request
    ),
    "embedded nul"
  )
  expect_identical(
    mget(
      c(
        "status",
        "sent",
        "closed"
      ),
      conn
    ),
    list(
      status = 500L,
      sent = "",
      closed = TRUE
    )
  )
})

test_that("http_handler() keeps UTF-8 text intact in a C locale", {
  echo <- function(
    text
  ) {
    text
  }
  conn <- fake_conn()
  request <- nano_request(
    paste0(
      '{"jsonrpc":"2.0","id":1,"method":"tools/call",',
      '"params":{"name":"echo","arguments":{"text":"Café ☕"}}}'
    )
  )
  withr::local_locale(
    c(
      LC_CTYPE = "C"
    )
  )

  http_handler(
    in_process_front(
      registry = list(
        echo = list(
          fun = "echo",
          tool = list(
            name = "echo",
            description = "Send the text back.",
            inputSchema = type_object(
              text = type_string()
            )$schema
          ),
          returns = "text"
        )
      ),
      envir = environment()
    ),
    NULL
  )(
    conn,
    request
  )
  while (length(conn$sent) == 0) {
    later::run_now(
      0.1
    )
  }

  expect_equal(
    conn$sent,
    paste0(
      '{"jsonrpc":"2.0","id":1,"result":{"content":',
      '[{"type":"text","text":"Café ☕"}]}}'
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
      stream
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
        "Cache-Control" = "no-cache",
        "X-Accel-Buffering" = "no"
      ),
      sent = 'data: {"jsonrpc":"2.0","method":"notifications/progress"}\n\n'
    )
  )
})

test_that("send_reply() tells the client it closes the connection after an answer", {
  conn <- fake_conn()

  send_reply(
    conn,
    http_response(
      202L
    ),
    new_stream(
      conn
    )
  )

  expect_identical(
    conn$headers,
    list(
      Connection = "close"
    )
  )
  expect_true(
    conn$closed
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
    front_answer = function(
      message,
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

session_stream <- function(
  conn = fake_conn()
) {
  stream <- new_stream(
    conn
  )
  stream$session <- new.env()
  stream
}

test_that("new_stream() numbers the events of a stream in a session, after an empty first one", {
  conn <- fake_conn()
  stream <- session_stream(
    conn
  )

  stream$send(
    "first"
  )

  expect_match(
    stream$id,
    "^[0-9a-f]{16}$"
  )
  expect_identical(
    conn$sent,
    paste0(
      "id: ",
      stream$id,
      c(
        "-0\ndata: \n\n",
        '-1\ndata: "first"\n\n'
      )
    )
  )
  expect_identical(
    stream$session$streams[[stream$id]],
    stream
  )
})

test_that("new_stream() keeps the events of a client that is gone", {
  gone <- function(data) {
    stop(
      "`conn` is not a valid connection"
    )
  }
  for (send in list(
    gone,
    function(data) {
      structure(
        7L,
        class = "errorValue"
      )
    }
  )) {
    conn <- fake_conn()
    conn$send <- send
    stream <- session_stream(
      conn
    )

    stream$send(
      "first"
    )

    expect_length(
      stream$events,
      2
    )
  }
})

test_that("send_reply() keeps a finished stream of a session for five minutes", {
  forget <- NULL
  local_mocked_bindings(
    later = function(func, delay) {
      forget <<- list(
        func = func,
        delay = delay
      )
    },
    .package = "later"
  )
  conn <- fake_conn()
  stream <- session_stream(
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
  kept <- !is.null(
    stream$session$streams[[stream$id]]
  )
  forget$func()

  expect_true(
    kept
  )
  expect_identical(
    forget$delay,
    300
  )
  expect_null(
    stream$session$streams[[stream$id]]
  )
  expect_true(
    conn$closed
  )
})

test_that("send_reply() resumes a stream on a new connection after the last event the client got", {
  first <- fake_conn()
  stream <- session_stream(
    first
  )
  stream$send(
    "first"
  )
  stream$send(
    "second"
  )
  second <- fake_conn()

  send_reply(
    second,
    list(
      stream = stream,
      after = 1
    ),
    new_stream(
      second
    )
  )
  replayed <- second$sent
  send_reply(
    first,
    http_reply(
      list(
        jsonrpc = "2.0",
        id = 1,
        result = empty_object()
      )
    ),
    stream
  )

  expect_true(
    first$closed
  )
  expect_identical(
    second$headers,
    list(
      "Content-Type" = "text/event-stream",
      "Cache-Control" = "no-cache",
      "X-Accel-Buffering" = "no"
    )
  )
  expect_identical(
    c(
      replayed,
      second$sent[[2]]
    ),
    paste0(
      "id: ",
      stream$id,
      c(
        '-2\ndata: "second"\n\n',
        '-3\ndata: {"jsonrpc":"2.0","id":1,"result":{}}\n\n'
      )
    )
  )
  expect_true(
    second$closed
  )
})

test_that("a stream of a session keeps its last 1000 events, and resumes from them", {
  stream <- session_stream()
  for (i in seq_len(1001)) {
    stream$send(
      i
    )
  }
  second <- fake_conn()

  send_reply(
    second,
    list(
      stream = stream,
      after = 999
    ),
    new_stream(
      second
    )
  )

  expect_length(
    stream$events,
    1000
  )
  expect_identical(
    second$sent,
    paste0(
      "id: ",
      stream$id,
      c(
        "-1000\ndata: 1000\n\n",
        "-1001\ndata: 1001\n\n"
      )
    )
  )
})

test_that("send_reply() replays a finished stream and closes it", {
  stream <- session_stream()
  stream$send(
    "first"
  )
  send_reply(
    stream$conn,
    http_reply(
      list(
        jsonrpc = "2.0",
        id = 1,
        result = empty_object()
      )
    ),
    stream
  )
  again <- fake_conn()

  send_reply(
    again,
    list(
      stream = stream,
      after = 0
    ),
    new_stream(
      again
    )
  )

  expect_identical(
    again$sent,
    paste0(
      "id: ",
      stream$id,
      c(
        '-1\ndata: "first"\n\n',
        '-2\ndata: {"jsonrpc":"2.0","id":1,"result":{}}\n\n'
      )
    )
  )
  expect_true(
    again$closed
  )
})

test_that("send_reply() keeps the stream of a GET open, and makes it the stream of the messages of the server", {
  conn <- fake_conn()
  stream <- new_stream(
    conn
  )
  session <- new.env()

  send_reply(
    conn,
    list(
      listen = session
    ),
    stream
  )
  session$notify(
    "update"
  )

  expect_identical(
    conn$headers,
    list(
      "Content-Type" = "text/event-stream",
      "Cache-Control" = "no-cache",
      "X-Accel-Buffering" = "no"
    )
  )
  expect_identical(
    conn$sent,
    paste0(
      "id: ",
      stream$id,
      c(
        "-0\ndata: \n\n",
        '-1\ndata: "update"\n\n'
      )
    )
  )
  expect_identical(
    session$streams[[stream$id]],
    stream
  )
  expect_false(
    conn$closed
  )
})

test_that("send_reply() closes the stream of the GET before, when a session sends a new one", {
  session <- new.env()
  first <- fake_conn()
  before <- new_stream(
    first
  )
  send_reply(
    first,
    list(
      listen = session
    ),
    before
  )
  second <- fake_conn()
  stream <- new_stream(
    second
  )

  send_reply(
    second,
    list(
      listen = session
    ),
    stream
  )
  session$notify(
    "update"
  )

  expect_true(
    first$closed
  )
  expect_true(
    before$closed
  )
  expect_length(
    first$sent,
    1
  )
  expect_named(
    session$streams,
    stream$id
  )
  expect_identical(
    second$sent[[2]],
    paste0(
      "id: ",
      stream$id,
      '-1\ndata: "update"\n\n'
    )
  )
})

test_that("keep_alive() writes comments on the stream of a GET until it closes, and its session is seen while they go through", {
  ticks <- list()
  local_mocked_bindings(
    later = function(func, delay) {
      ticks[[length(ticks) + 1]] <<- func
    },
    .package = "later"
  )
  long_ago <- Sys.time() - 1000
  session <- new.env()
  session$seen <- long_ago
  conn <- fake_conn()
  stream <- new_stream(
    conn
  )
  send_reply(
    conn,
    list(
      listen = session
    ),
    stream
  )

  ticks[[1]]()
  seen <- session$seen
  session$seen <- long_ago
  conn$send <- function(data) {
    stop(
      "`conn` is not a valid connection"
    )
  }
  ticks[[2]]()
  unseen <- session$seen
  stream$closed <- TRUE
  ticks[[3]]()

  expect_identical(
    conn$sent[[2]],
    ":\n\n"
  )
  expect_gt(
    seen,
    long_ago
  )
  expect_identical(
    unseen,
    long_ago
  )
  expect_length(
    ticks,
    3
  )
})

test_that("deliver() runs the on_lost hook of a stream once, when its client has left", {
  conn <- fake_conn()
  conn$send <- function(data) {
    structure(
      7L,
      class = "errorValue"
    )
  }
  stream <- new_stream(
    conn
  )
  lost <- 0
  stream$on_lost <- function() {
    lost <<- lost + 1
  }

  deliver(
    stream,
    ":\n\n"
  )
  deliver(
    stream,
    ":\n\n"
  )

  expect_identical(
    lost,
    1
  )
})

test_that("keep_alive() writes a comment on an open stream that can be lost, until it closes", {
  stream <- new_stream(
    fake_conn()
  )
  stream$open <- TRUE
  stream$on_lost <- function() {
    NULL
  }
  plain <- new_stream(
    fake_conn()
  )
  plain$open <- TRUE

  keep_alive(
    stream,
    0.01
  )
  keep_alive(
    plain,
    0.01
  )
  deadline <- Sys.time() + 5
  while (length(stream$conn$sent) < 2 && Sys.time() < deadline) {
    later::run_now(
      0.05
    )
  }
  stream$closed <- TRUE
  later::run_now(
    0.05
  )
  sent <- stream$conn$sent
  later::run_now(
    0.05
  )

  expect_gte(
    length(
      sent
    ),
    2
  )
  expect_true(
    all(
      sent == ":\n\n"
    )
  )
  expect_identical(
    stream$conn$sent,
    sent
  )
  expect_length(
    plain$conn$sent,
    0
  )
})
