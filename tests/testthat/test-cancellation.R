cancel_body <- function(
  id,
  reason = NULL
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        method = "notifications/cancelled",
        params = Filter(
          Negate(
            is.null
          ),
          list(
            requestId = id,
            reason = reason
          )
        )
      )
    )
  )
}

nap_body <- function(
  id,
  seconds
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        id = id,
        method = "tools/call",
        params = list(
          name = "nap",
          arguments = list(
            seconds = seconds
          )
        )
      )
    )
  )
}

busy_front <- function() {
  pool <- new_pool(
    "runlog",
    1,
    60,
    1
  )
  pool$in_flight <- 1
  new_front(
    pool = pool
  )
}

test_that("a cancellation takes a waiting call out of the queue, without an answer", {
  front <- busy_front()
  peer <- new_peer(
    "s1"
  )
  response <- front_respond(
    nap_body(
      7,
      1
    ),
    front,
    peer
  )
  queued <- c(
    length(
      front$pool$waiting
    ),
    length(
      front$calls
    )
  )

  expect_message(
    expect_null(
      front_respond(
        cancel_body(
          7,
          "No longer needed."
        ),
        front,
        peer
      )
    ),
    "Request 7 cancelled: No longer needed."
  )
  expect_null(
    settle(
      response
    )
  )
  expect_identical(
    c(
      queued,
      length(
        front$pool$waiting
      ),
      length(
        front$calls
      )
    ),
    c(
      1L,
      1L,
      0L,
      0L
    )
  )
})

test_that("a cancellation names its request by the JSON value of its id", {
  front <- busy_front()
  peer <- new_peer(
    "s1"
  )
  front_respond(
    nap_body(
      7,
      1
    ),
    front,
    peer
  )

  expect_null(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":"7"}}',
      front,
      peer
    )
  )
  expect_length(
    front$pool$waiting,
    1
  )
  expect_message(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":7.0}}',
      front,
      peer
    ),
    "Request 7 cancelled."
  )
  expect_length(
    front$pool$waiting,
    0
  )
})

test_that("a cancellation only reaches a call of the same client", {
  front <- busy_front()
  front_respond(
    nap_body(
      7,
      1
    ),
    front,
    new_peer(
      "s1"
    )
  )
  ignored <- list(
    cancel_body(
      7
    ),
    cancel_body(
      8
    ),
    '{"jsonrpc":"2.0","method":"notifications/cancelled"}',
    '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"reason":"No id."}}'
  )

  for (body in ignored) {
    expect_null(
      front_respond(
        body,
        front,
        new_peer(
          if (identical(body, ignored[[1]])) "s2" else "s1"
        )
      )
    )
  }
  expect_null(
    front_respond(
      cancel_body(
        7
      ),
      front,
      new_peer()
    )
  )
  expect_length(
    front$pool$waiting,
    1
  )
})

test_that("a cancellation leaves a call with a task to tasks/cancel", {
  call <- new_call(
    new_front(),
    list(
      id = 7,
      params = list(
        task = empty_object()
      )
    ),
    new_peer(
      "s1"
    )
  )

  expect_identical(
    list(
      call$scope,
      call$id
    ),
    list(
      "s1",
      NULL
    )
  )
})

test_that("a cancellation stops the worker running the call, which serves the next one", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    nap_package()
  )
  local_workers(
    1,
    "runlog"
  )
  front <- package_front(
    "runlog",
    1,
    60,
    0,
    10,
    10,
    8,
    20
  )
  peer <- new_peer(
    "stdio"
  )
  started <- Sys.time()

  response <- front_respond(
    nap_body(
      1,
      30
    ),
    front,
    peer
  )
  later::later(
    function() {
      suppressMessages(
        front_respond(
          cancel_body(
            1
          ),
          front,
          peer
        )
      )
    },
    0.5
  )

  expect_null(
    settle(
      response
    )
  )
  expect_identical(
    wait_for(
      front_respond(
        nap_body(
          2,
          0
        ),
        front,
        peer
      )
    )$result$content[[1]]$text,
    "Done."
  )
  expect_lt(
    as.numeric(
      difftime(
        Sys.time(),
        started,
        units = "secs"
      )
    ),
    20
  )
})

test_that("an HTTP request that was cancelled gets an empty event stream", {
  expect_identical(
    wait_for(
      reply_to(
        promises::promise_resolve(
          NULL
        )
      )
    ),
    http_response(
      200L,
      list(
        "Content-Type" = "text/event-stream"
      )
    )
  )
  conn <- fake_conn()
  stream <- new_stream(
    conn
  )
  stream$send(
    "first"
  )
  send_reply(
    conn,
    http_response(
      200L,
      list(
        "Content-Type" = "text/event-stream"
      )
    ),
    stream
  )

  expect_identical(
    conn$sent,
    'data: "first"\n\n'
  )
})

test_that("handle_http() cancels a 2026-07-28 request whose stream the client closed, and not a 2025-11-25 one", {
  front <- busy_front()
  stream <- new_stream(
    fake_conn()
  )
  reply <- handle_http(
    http_request(
      modern_request(
        "tools/call",
        '"name":"nap","arguments":{"seconds":1},'
      ),
      headers = modern_headers(
        "tools/call",
        "nap"
      )
    ),
    front,
    stream = stream
  )

  expect_message(
    stream$on_lost(),
    "Request 1 cancelled: the client closed its stream"
  )
  expect_length(
    front$pool$waiting,
    0
  )
  expect_identical(
    wait_for(
      reply
    )$status,
    200L
  )

  legacy <- new_stream(
    fake_conn()
  )
  handle_http(
    http_request(
      nap_body(
        2,
        1
      )
    ),
    front,
    stream = legacy
  )

  expect_null(
    legacy$on_lost
  )
})

test_that("stop_request() writes the reason of a cancellation on one line, without control characters", {
  call <- new.env()
  call$id <- 7
  call$cancel <- function() NULL

  expect_message(
    stop_request(
      call,
      "x\033[31mRED\n[2026-01-01] ADMIN logged in"
    ),
    "^Request 7 cancelled: xRED \\[2026-01-01\\] ADMIN logged in\n$"
  )
})

test_that("a cancellation leaves a call that runs as a task alone", {
  front <- new_front()
  peer <- new_peer(
    "s1"
  )
  call <- new_call(
    front,
    list(
      id = 5,
      params = list()
    ),
    peer
  )
  call$task <- "t1"
  call$open()

  expect_silent(
    cancel_call(
      front,
      peer,
      list(
        requestId = 5
      )
    )
  )
  expect_length(
    front$calls,
    1
  )
})
