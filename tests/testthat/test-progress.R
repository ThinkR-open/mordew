test_that("report_progress() does nothing outside a call that asks for progress", {
  outside <- report_progress(
    1
  )
  socket <- local_worker_call(
    progress = FALSE
  )
  report_progress(
    1
  )

  expect_null(
    outside
  )
  expect_null(
    received(
      socket
    )
  )
})

test_that("report_progress() checks its arguments, inside a call or not", {
  expect_error(
    report_progress(
      "half"
    ),
    "`progress` must be a finite number."
  )
  expect_error(
    report_progress(
      1,
      total = c(
        1,
        2
      )
    ),
    "`total` must be a finite number or NULL."
  )
  expect_error(
    report_progress(
      1,
      message = 2
    ),
    "`message` must be a string or NULL."
  )
})

test_that("report_progress() sends the progress of the call to the front", {
  socket <- local_worker_call()

  report_progress(
    1,
    4,
    "First lap."
  )

  expect_identical(
    received(
      socket
    ),
    '{"key":"k1","method":"notifications/progress","params":{"progress":1,"total":4,"message":"First lap."}}'
  )
})

test_that("report_progress() refuses a progress that does not increase", {
  local_worker_call()
  report_progress(
    2
  )

  expect_error(
    report_progress(
      2
    ),
    "Progress must increase: 2 comes after 2."
  )
})

test_that("report_progress() sends at most ten progress notifications per second", {
  socket <- local_worker_call()

  report_progress(
    1
  )
  report_progress(
    2
  )
  Sys.sleep(
    0.15
  )
  report_progress(
    3
  )

  expect_identical(
    c(
      received(
        socket
      ),
      received(
        socket
      ),
      received(
        socket
      )
    ),
    c(
      '{"key":"k1","method":"notifications/progress","params":{"progress":1}}',
      '{"key":"k1","method":"notifications/progress","params":{"progress":3}}'
    )
  )
})

test_that("send_end() sends the last progress the limit held back, then the end marker", {
  socket <- local_worker_call()

  report_progress(
    1,
    3
  )
  report_progress(
    2,
    3
  )
  report_progress(
    3,
    3
  )
  send_end(
    the$call
  )

  expect_identical(
    c(
      received(
        socket
      ),
      received(
        socket
      ),
      received(
        socket
      )
    ),
    c(
      '{"key":"k1","method":"notifications/progress","params":{"progress":1,"total":3}}',
      '{"key":"k1","method":"notifications/progress","params":{"progress":3,"total":3}}',
      '{"key":"k1","method":"end","params":null}'
    )
  )
})

test_that("send_end() gives up after one second, when no front reads the channel", {
  call <- list(
    url = paste0(
      "inproc://mordew-no-front-",
      nanonext::random(
        4
      )
    ),
    key = "k1"
  )
  for (message in 1:32) {
    send_front(
      call,
      "notifications/message",
      NULL
    )
  }
  started <- Sys.time()

  send_end(
    call
  )

  expect_lt(
    as.numeric(
      difftime(
        Sys.time(),
        started,
        units = "secs"
      )
    ),
    3
  )
})

test_that("forward_message() sends the progress to the client of the call, with its token", {
  sent <- list()
  front <- new_front()
  call <- new_call(
    front,
    list(
      params = list(
        `_meta` = list(
          progressToken = "p1"
        )
      )
    ),
    new_peer(
      send = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )
  call$open()

  forward_message(
    front,
    paste0(
      '{"key":"',
      call$key,
      '","method":"notifications/progress","params":{"progress":1,"total":4}}'
    )
  )
  forward_message(
    front,
    '{"key":"gone","method":"notifications/progress","params":{"progress":2}}'
  )

  expect_identical(
    sent,
    list(
      list(
        jsonrpc = "2.0",
        method = "notifications/progress",
        params = list(
          progressToken = "p1",
          progress = 1L,
          total = 4L
        )
      )
    )
  )
})

test_that("forward_message() ends a call on its end marker, and sends nothing to the client", {
  sent <- list()
  front <- new_front()
  call <- new_call(
    front,
    list(),
    new_peer(
      send = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )
  call$open()
  marker <- paste0(
    '{"key":"',
    call$key,
    '","method":"end","params":null}'
  )

  forward_message(
    front,
    marker
  )
  ended <- FALSE
  call$end <- function() {
    ended <<- TRUE
  }
  forward_message(
    front,
    marker
  )

  expect_true(
    ended
  )
  expect_identical(
    sent,
    list()
  )
})

test_that("forward_message() does not read the file that its text names", {
  sent <- list()
  front <- new_front()
  call <- new_call(
    front,
    list(
      params = list(
        `_meta` = list(
          progressToken = "p1"
        )
      )
    ),
    new_peer(
      send = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )
  call$open()
  notification <- withr::local_tempfile()
  writeLines(
    paste0(
      '{"key":"',
      call$key,
      '","method":"notifications/progress","params":{"progress":1}}'
    ),
    notification
  )

  expect_error(
    forward_message(
      front,
      notification
    ),
    "lexical error"
  )
  expect_identical(
    sent,
    list()
  )
})

test_that("channel_receive() keeps forwarding after a text it cannot read, and logs the error", {
  sent <- list()
  front <- new_front()
  front$channel <- new_channel()
  withr::defer(
    close(
      front$channel$socket
    )
  )
  call <- new_call(
    front,
    list(
      params = list(
        `_meta` = list(
          progressToken = "p1"
        )
      )
    ),
    new_peer(
      send = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )
  call$open()
  channel_receive(
    front
  )
  worker <- nanonext::socket(
    "push",
    dial = front$channel$url
  )
  withr::defer(
    close(
      worker
    )
  )
  nanonext::send(
    worker,
    "not json",
    mode = "raw",
    block = 500
  )
  nanonext::send(
    worker,
    paste0(
      '{"key":"',
      call$key,
      '","method":"notifications/progress","params":{"progress":1}}'
    ),
    mode = "raw",
    block = 500
  )

  expect_message(
    {
      deadline <- Sys.time() + 10
      while (length(sent) == 0 && Sys.time() < deadline) {
        later::run_now(
          0.1
        )
      }
    },
    "lexical error"
  )
  expect_identical(
    lapply(
      sent,
      `[[`,
      "params"
    ),
    list(
      list(
        progressToken = "p1",
        progress = 1L
      )
    )
  )
})

test_that("channel_receive() reads the channel with a condition variable", {
  front <- new_front()
  front$channel <- new_channel()
  withr::defer(
    close(
      front$channel$socket
    )
  )
  signal <- NULL
  local_mocked_bindings(
    recv_aio = function(con, mode, cv = NULL) {
      signal <<- cv
      promises::promise(
        function(resolve, reject) {
          NULL
        }
      )
    },
    .package = "nanonext"
  )

  channel_receive(
    front
  )

  expect_s3_class(
    signal,
    "conditionVariable"
  )
})

test_that("new_call() takes a progress token that is a string or an integer", {
  token_of <- function(token) {
    new_call(
      new_front(),
      list(
        params = list(
          `_meta` = list(
            progressToken = token
          )
        )
      ),
      new_peer()
    )$token
  }

  expect_identical(
    list(
      token_of(
        "p1"
      ),
      token_of(
        7L
      ),
      token_of(
        1.5
      ),
      token_of(
        list(
          "p1"
        )
      )
    ),
    list(
      "p1",
      7L,
      NULL,
      NULL
    )
  )
})

test_that("new_call() gives the worker the channel of the front, and whether the client wants progress", {
  front <- new_front()
  front$channel <- list(
    url = "inproc://channel"
  )
  channel_of <- function(front, token) {
    call <- new_call(
      front,
      list(
        params = list(
          `_meta` = list(
            progressToken = token
          )
        )
      ),
      new_peer()
    )
    call$channel
  }

  expect_identical(
    channel_of(
      front,
      "p1"
    )[c(
      "url",
      "progress"
    )],
    list(
      url = "inproc://channel",
      progress = TRUE
    )
  )
  expect_false(
    channel_of(
      front,
      NULL
    )$progress
  )
})

progress_package <- function(
  env = parent.frame()
) {
  local_tool_package(
    env,
    tools = c(
      "#' Laps",
      "#'",
      "#' Counts the laps of a run, telling how far it got.",
      "#'",
      "#' @mcpTool",
      "#' @mcpReturns text",
      "count_laps <- function() {",
      "  for (lap in 1:2) {",
      "    mordew::report_progress(lap, 2, paste(\"Lap\", lap))",
      "    Sys.sleep(0.2)",
      "  }",
      "  \"2 laps\"",
      "}"
    )
  )
}

test_that("a tool call sends its progress to the client, then its answer", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    progress_package()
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
  withr::defer(
    close(
      front$channel$socket
    )
  )
  sent <- list()

  response <- wait_for(
    front_respond(
      '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"count_laps","_meta":{"progressToken":"p1"}}}',
      front,
      new_peer(
        send = function(message) {
          sent[[length(sent) + 1]] <<- message
        }
      )
    )
  )

  expect_identical(
    lapply(
      sent,
      `[[`,
      "params"
    ),
    list(
      list(
        progressToken = "p1",
        progress = 1L,
        total = 2L,
        message = "Lap 1"
      ),
      list(
        progressToken = "p1",
        progress = 2L,
        total = 2L,
        message = "Lap 2"
      )
    )
  )
  expect_identical(
    response$result$content[[1]]$text,
    "2 laps"
  )
  expect_length(
    front$calls,
    0
  )
})
