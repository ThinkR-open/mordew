test_that("log_message() does nothing outside a call", {
  expect_null(
    log_message(
      "Slow disk."
    )
  )
})

test_that("log_message() checks its arguments, inside a call or not", {
  expect_error(
    log_message(
      "Slow disk.",
      "loud"
    ),
    "`level` must be one of debug, info, notice, warning, error, critical, alert, emergency.",
    fixed = TRUE
  )
  expect_error(
    log_message(
      "Slow disk.",
      logger = 1
    ),
    "`logger` must be a string or NULL.",
    fixed = TRUE
  )
  expect_error(
    log_message(
      sum
    ),
    "`data` must be text, a number, a logical or a list.",
    fixed = TRUE
  )
})

test_that("log_message() sends the log of the call to the front, named after the package", {
  socket <- local_worker_call(
    progress = FALSE
  )

  log_message(
    "Slow \033[31mdisk.",
    "warning"
  )
  log_message(
    list(
      file = "laps\033[31m.csv",
      laps = 2
    ),
    logger = "reader"
  )

  expect_identical(
    c(
      received(
        socket
      ),
      received(
        socket
      )
    ),
    c(
      '{"key":"k1","method":"notifications/message","params":{"level":"warning","logger":"runlog","data":"Slow disk."}}',
      '{"key":"k1","method":"notifications/message","params":{"level":"info","logger":"reader","data":{"file":"laps.csv","laps":2}}}'
    )
  )
})

test_that("log_message() drops a log it cannot write as JSON, and the call goes on", {
  socket <- local_worker_call(
    progress = FALSE
  )

  expect_no_error(
    log_message(
      list(
        e = new.env()
      )
    )
  )
  log_message(
    "Next."
  )

  expect_identical(
    received(
      socket
    ),
    '{"key":"k1","method":"notifications/message","params":{"level":"info","logger":"runlog","data":"Next."}}'
  )
})

test_that("log_message() sends at most ten logs per second", {
  socket <- local_worker_call()

  for (lap in 1:12) {
    log_message(
      lap
    )
  }
  Sys.sleep(
    1.05
  )
  log_message(
    13
  )
  logs <- character()
  repeat {
    text <- received(
      socket
    )
    if (is.null(text)) {
      break
    }
    logs <- c(
      logs,
      text
    )
  }

  expect_length(
    logs,
    11
  )
})

set_level_body <- function(
  params
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "logging/setLevel",
        params = params
      )
    )
  )
}

test_that("front_respond() keeps the log level the client sets", {
  front <- new_front()
  peer <- new_peer(
    "stdio"
  )
  set_level <- function(params, peer) {
    front_respond(
      set_level_body(
        params
      ),
      front,
      peer
    )
  }

  expect_identical(
    set_level(
      list(
        level = "error"
      ),
      peer
    ),
    list(
      jsonrpc = "2.0",
      id = 1L,
      result = empty_object()
    )
  )
  expect_identical(
    peer$session$level,
    "error"
  )
  expect_identical(
    list(
      set_level(
        list(
          level = "loud"
        ),
        peer
      )$error,
      set_level(
        "error",
        peer
      )$error$code,
      set_level(
        list(
          level = "error"
        ),
        new_peer()
      )$error
    ),
    list(
      list(
        code = -32602,
        message = "The log level must be one of debug, info, notice, warning, error, critical, alert, emergency."
      ),
      -32602,
      list(
        code = -32603,
        message = "The server keeps the log level of a session, and this request has none."
      )
    )
  )
  expect_null(
    front_respond(
      '{"jsonrpc":"2.0","method":"logging/setLevel","params":{"level":"debug"}}',
      front,
      peer
    )
  )
  expect_identical(
    peer$session$level,
    "error"
  )
})

test_that("forward_message() sends the logs at the level of the session or above, info by default", {
  sent <- list()
  front <- new_front()
  peer <- new_peer(
    send = function(message) {
      sent[[length(sent) + 1]] <<- message
    }
  )
  call <- new_call(
    front,
    list(),
    peer
  )
  call$open()
  log <- function(level) {
    forward_message(
      front,
      paste0(
        '{"key":"',
        call$key,
        '","method":"notifications/message","params":{"level":"',
        level,
        '","logger":"runlog","data":"Slow disk."}}'
      )
    )
  }

  log(
    "debug"
  )
  log(
    "info"
  )
  peer$session$level <- "error"
  log(
    "warning"
  )
  log(
    "critical"
  )

  expect_identical(
    sent,
    list(
      list(
        jsonrpc = "2.0",
        method = "notifications/message",
        params = list(
          level = "info",
          logger = "runlog",
          data = "Slow disk."
        )
      ),
      list(
        jsonrpc = "2.0",
        method = "notifications/message",
        params = list(
          level = "critical",
          logger = "runlog",
          data = "Slow disk."
        )
      )
    )
  )
})

test_that("a tool call sends its logs to the client, then its answer", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Laps",
        "#'",
        "#' Counts the laps of a run, and logs what it read.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "count_laps <- function() {",
        "  mordew::log_message(\"Reading the laps.\", \"debug\")",
        "  mordew::log_message(list(laps = 2, file = \"laps.csv\"), \"warning\")",
        "  \"2 laps\"",
        "}"
      )
    )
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
      '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"count_laps"}}',
      front,
      new_peer(
        "stdio",
        send = function(message) {
          sent[[length(sent) + 1]] <<- message
        }
      )
    )
  )

  expect_identical(
    sent,
    list(
      list(
        jsonrpc = "2.0",
        method = "notifications/message",
        params = list(
          level = "warning",
          logger = "runlog",
          data = list(
            laps = 2L,
            file = "laps.csv"
          )
        )
      )
    )
  )
  expect_identical(
    response$result$content[[1]]$text,
    "2 laps"
  )
})
