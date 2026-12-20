whoami_package <- function(
  env = parent.frame()
) {
  local_tool_package(
    env,
    tools = c(
      "#' Who am I",
      "#'",
      "#' Gives the process ID of the R process that runs the tool.",
      "#'",
      "#' @mcpTool",
      "#' @mcpReturns text",
      "whoami <- function() {",
      "  as.character(Sys.getpid())",
      "}"
    )
  )
}

whoami_resource_package <- function(
  env = parent.frame()
) {
  local_tool_package(
    env,
    tools = c(
      "#' Who am I",
      "#'",
      "#' The process ID of the R process that reads the resource.",
      "#'",
      "#' @mcpResource runlog://whoami",
      "whoami <- function() {",
      "  as.character(Sys.getpid())",
      "}"
    )
  )
}

resource_read_body <- '{"jsonrpc":"2.0","id":1,"method":"resources/read","params":{"uri":"runlog://whoami"}}'

tool_call_body <- function(
  name,
  arguments = empty_object()
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = name,
          arguments = arguments
        )
      )
    )
  )
}

test_that("worker_respond() answers a message with the tools of the package", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_identical(
    worker_respond(
      json_message(
        tool_call_body(
          "echo",
          list(
            text = "trail"
          )
        )
      ),
      "runlog",
      server_identity(
        "runlog"
      ),
      .libPaths()
    )$result$content[[1]]$text,
    "trail"
  )
})

test_that("worker_respond() tells the front that the call ended, after its notifications", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Laps",
        "#'",
        "#' Counts the laps of a run, and says how far it got.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "count_laps <- function() {",
        "  mordew::report_progress(1)",
        "  \"2 laps\"",
        "}"
      )
    )
  )
  url <- paste0(
    "inproc://mordew-channel-",
    nanonext::random(
      4
    )
  )
  socket <- nanonext::socket(
    "pull",
    listen = url
  )
  withr::defer(
    close(
      socket
    )
  )

  worker_respond(
    json_message(
      tool_call_body(
        "count_laps"
      )
    ),
    "runlog",
    server_identity(
      "runlog"
    ),
    .libPaths(),
    list(
      url = url,
      key = "k1",
      progress = TRUE
    )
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
      '{"key":"k1","method":"notifications/progress","params":{"progress":1}}',
      '{"key":"k1","method":"end","params":null}'
    )
  )
})

local_answered_front <- function(
  env = parent.frame()
) {
  local_dev_package(
    env = env
  )
  local_mocked_bindings(
    in_worker = function(
      message,
      package,
      server,
      timeout,
      call
    ) {
      promises::promise_resolve(
        list(
          jsonrpc = "2.0",
          id = 1,
          result = list(
            content = list(
              list(
                type = "text",
                text = "trail"
              )
            )
          )
        )
      )
    },
    .env = env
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
    ),
    envir = env
  )
  front
}

test_that("a call answers after the notifications that reach the front after its result", {
  skip_if_not_installed(
    "processx"
  )
  front <- local_answered_front()
  sent <- list()
  answer <- front_respond(
    tool_call_body(
      "echo",
      list(
        text = "trail"
      )
    ),
    front,
    new_peer(
      "stdio",
      send = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )
  key <- names(
    front$calls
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
  later::later(
    function() {
      for (text in c(
        paste0(
          '{"key":"',
          key,
          '","method":"notifications/message","params":{"level":"warning","data":"Reading the laps."}}'
        ),
        paste0(
          '{"key":"',
          key,
          '","method":"end","params":null}'
        )
      )) {
        nanonext::send(
          worker,
          text,
          mode = "raw",
          block = 500
        )
      }
    },
    0.2
  )

  response <- wait_for(
    answer
  )

  expect_identical(
    lapply(
      sent,
      `[[`,
      "method"
    ),
    list(
      "notifications/message"
    )
  )
  expect_identical(
    response$result$content[[1]]$text,
    "trail"
  )
})

test_that("a call whose worker sends no end marker answers after one second", {
  skip_if_not_installed(
    "processx"
  )
  front <- local_answered_front()
  started <- Sys.time()

  response <- wait_for(
    front_respond(
      tool_call_body(
        "echo",
        list(
          text = "trail"
        )
      ),
      front
    )
  )

  expect_gte(
    as.numeric(
      difftime(
        Sys.time(),
        started,
        units = "secs"
      )
    ),
    0.9
  )
  expect_identical(
    response$result$content[[1]]$text,
    "trail"
  )
})

test_that("worker_respond() gives a tool the answers and the capabilities of the client", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Pick a colour",
        "#'",
        "#' Asks the user for a colour.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "pick_colour <- function() {",
        "  answer <- mordew::ask(",
        "    colour = mordew::input_form(\"Colour?\", colour = mordew::type_string())",
        "  )",
        "  paste(answer$colour$content$colour, mordew::can_ask(mordew::input_roots()))",
        "}"
      )
    )
  )

  expect_identical(
    worker_respond(
      json_message(
        tool_call_body(
          "pick_colour"
        )
      ),
      "runlog",
      server_identity(
        "runlog"
      ),
      .libPaths(),
      inputs = list(
        answers = list(
          colour = list(
            action = "accept",
            content = list(
              colour = "teal"
            )
          )
        ),
        client = list(
          roots = empty_object()
        )
      )
    )$result$content[[1]]$text,
    "teal TRUE"
  )
  expect_null(
    the$inputs
  )
})

test_that("worker_respond() reads a resource of the package", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    whoami_resource_package()
  )

  expect_identical(
    worker_respond(
      json_message(
        resource_read_body
      ),
      "runlog",
      server_identity(
        "runlog"
      ),
      .libPaths()
    )$result$contents[[1]]$text,
    as.character(
      Sys.getpid()
    )
  )
})

test_that("handle_http() runs a tool call in a worker and answers with a promise", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    whoami_package()
  )
  local_workers(
    1,
    "runlog"
  )

  response <- wait_for(
    handle_http(
      http_request(
        tool_call_body(
          "whoami"
        )
      ),
      worker_front()
    )
  )

  expect_identical(
    response$status,
    200L
  )
  expect_false(
    identical(
      jsonlite::fromJSON(
        response$body
      )$result$content$text,
      as.character(
        Sys.getpid()
      )
    )
  )
})

test_that("handle_http() reads a resource in a worker", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    whoami_resource_package()
  )
  local_workers(
    1,
    "runlog"
  )

  response <- wait_for(
    handle_http(
      http_request(
        resource_read_body
      ),
      worker_front()
    )
  )

  expect_identical(
    response$status,
    200L
  )
  expect_false(
    identical(
      jsonlite::fromJSON(
        response$body
      )$result$contents$text,
      as.character(
        Sys.getpid()
      )
    )
  )
})

whoami_prompt_package <- function(
  env = parent.frame()
) {
  local_tool_package(
    env,
    tools = c(
      "#' Who am I",
      "#'",
      "#' Asks who runs the prompt, with the process ID of the R process.",
      "#'",
      "#' @mcpPrompt",
      "whoami <- function() {",
      "  as.character(Sys.getpid())",
      "}"
    )
  )
}

prompt_get_body <- '{"jsonrpc":"2.0","id":1,"method":"prompts/get","params":{"name":"whoami"}}'

test_that("worker_respond() gets a prompt of the package", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    whoami_prompt_package()
  )

  expect_identical(
    worker_respond(
      json_message(
        prompt_get_body
      ),
      "runlog",
      server_identity(
        "runlog"
      ),
      .libPaths()
    )$result$messages[[1]]$content$text,
    as.character(
      Sys.getpid()
    )
  )
})

test_that("handle_http() gets a prompt in a worker", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    whoami_prompt_package()
  )
  local_workers(
    1,
    "runlog"
  )

  response <- wait_for(
    handle_http(
      http_request(
        prompt_get_body
      ),
      worker_front()
    )
  )

  expect_identical(
    response$status,
    200L
  )
  expect_false(
    identical(
      jsonlite::fromJSON(
        response$body
      )$result$messages$content$text,
      as.character(
        Sys.getpid()
      )
    )
  )
})

test_that("start_workers() loads an installed package in the workers", {
  skip_if_not_installed(
    "mirai"
  )
  local_install(
    whoami_package()
  )
  withr::defer(
    unloadNamespace(
      "runlog"
    )
  )
  local_workers(
    1,
    "runlog"
  )

  response <- in_worker(
    json_message(
      tool_call_body(
        "whoami"
      )
    ),
    "runlog",
    server_identity(
      "runlog"
    ),
    60
  )[]
  pid <- response$result$content[[1]]$text

  expect_match(
    pid,
    "^[0-9]+$"
  )
  expect_false(
    identical(
      pid,
      as.character(
        Sys.getpid()
      )
    )
  )
})

test_that("handle_http() answers a body that is not JSON in the front, with workers", {
  expect_identical(
    handle_http(
      http_request(
        "not json"
      ),
      new_front(
        pool = new_pool(
          "runlog",
          1,
          60,
          0
        )
      )
    )$status,
    400L
  )
})

tool_text <- function(
  response
) {
  jsonlite::fromJSON(
    response$body
  )$result$content$text
}

test_that("handle_http() answers busy when every worker runs a call and the queue is full", {
  pool <- new_pool(
    "runlog",
    1,
    60,
    1
  )
  pool$in_flight <- 1
  pool$waiting <- list(
    function() {
      NULL
    }
  )

  expect_identical(
    tool_text(
      handle_http(
        http_request(
          tool_call_body(
            "whoami"
          )
        ),
        new_front(
          pool = pool
        )
      )
    ),
    "The server is busy: retry later."
  )
})

test_that("handle_http() answers busy with a JSON-RPC error to a call that is not a tool call", {
  pool <- new_pool(
    "runlog",
    1,
    60,
    1
  )
  pool$in_flight <- 1
  pool$waiting <- list(
    function() {
      NULL
    }
  )

  expect_identical(
    handle_http(
      http_request(
        resource_read_body
      ),
      new_front(
        pool = pool
      )
    )$body,
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"The server is busy: retry later."}}'
  )
})

test_that("handle_http() stops a tool call that runs too long", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Wait",
        "#'",
        "#' Waits for some seconds.",
        "#'",
        "#' @param seconds Seconds to wait.",
        "#'",
        "#' @mcpTool",
        "#' @mcpType seconds type_number(min = 0)",
        "#' @mcpReturns text",
        "nap <- function(seconds) {",
        "  Sys.sleep(seconds)",
        "  \"Done.\"",
        "}"
      )
    )
  )
  local_workers(
    1,
    "runlog"
  )
  front <- worker_front(
    timeout = 1,
    queue = 0
  )

  response <- wait_for(
    handle_http(
      http_request(
        tool_call_body(
          "nap",
          list(
            seconds = 10
          )
        )
      ),
      front
    )
  )

  deadline <- Sys.time() + 5
  while (front$pool$in_flight > 0 && Sys.time() < deadline) {
    later::run_now(
      0.1
    )
  }

  expect_identical(
    tool_text(
      response
    ),
    "The tool did not finish within 1 seconds."
  )
  expect_identical(
    front$pool$in_flight,
    0
  )
})

test_that("handle_http() sets no time limit when the timeout is Inf", {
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

  response <- wait_for(
    handle_http(
      http_request(
        tool_call_body(
          "nap",
          list(
            seconds = 0
          )
        )
      ),
      worker_front(
        timeout = Inf
      )
    )
  )

  expect_identical(
    tool_text(
      response
    ),
    "Done."
  )
})

test_that("start_workers() keeps what a worker and its children write to stdout out of the stdout of the server", {
  skip_if_not_installed(
    "mirai"
  )
  script <- withr::local_tempfile(
    fileext = ".R"
  )
  writeLines(
    "NULL",
    script
  )
  code <- paste0(
    ".libPaths(c(",
    deparse(
      mordew_lib()
    ),
    ", .libPaths())); ",
    "mordew:::start_workers(1, ",
    deparse(
      script
    ),
    "); ",
    "invisible(mirai::mirai(system(\"echo CHILD-STDOUT\"))[]); ",
    "invisible(mirai::daemons(0)); ",
    "cat(\"DONE\\n\")"
  )

  output <- system2(
    rscript(),
    c(
      "--no-init-file",
      "-e",
      shQuote(
        code
      )
    ),
    stdout = TRUE,
    stderr = FALSE
  )

  expect_identical(
    output,
    "DONE"
  )
})

test_that("handle_http() keeps a worker that runs past the timeout busy until it ends", {
  skip_if_not_installed(
    "mirai"
  )
  skip_on_os(
    "windows"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Snooze",
        "#'",
        "#' Sleeps in a process R cannot interrupt.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "snooze <- function() {",
        "  system(\"sleep 3\")",
        "  \"Awake.\"",
        "}",
        "",
        "#' Hello",
        "#'",
        "#' Says hello.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "hello <- function() {",
        "  \"Hello.\"",
        "}"
      )
    )
  )
  local_workers(
    1,
    "runlog"
  )
  front <- worker_front(
    timeout = 1,
    queue = 1
  )
  call_tool_over_http <- function(name) {
    handle_http(
      http_request(
        tool_call_body(
          name
        )
      ),
      front
    )
  }

  snoozed <- call_tool_over_http(
    "snooze"
  )
  greeted <- call_tool_over_http(
    "hello"
  )

  expect_identical(
    c(
      tool_text(
        wait_for(
          snoozed
        )
      ),
      tool_text(
        wait_for(
          greeted
        )
      )
    ),
    c(
      "The tool did not finish within 1 seconds.",
      "Hello."
    )
  )
})

test_that("handle_http() answers when the worker running a tool stops", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Quit",
        "#'",
        "#' Stops R.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "stop_r <- function() {",
        "  quit(save = \"no\", status = 1)",
        "}"
      )
    )
  )
  local_workers(
    1,
    "runlog"
  )

  response <- wait_for(
    handle_http(
      http_request(
        tool_call_body(
          "stop_r"
        )
      ),
      worker_front()
    )
  )

  expect_match(
    tool_text(
      response
    ),
    "^The worker running the tool stopped"
  )
})

test_that("handle_http() queues a call until a worker is free, then times its run only", {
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
  front <- worker_front(
    timeout = 1.5,
    queue = 1
  )
  call_nap <- function() {
    handle_http(
      http_request(
        tool_call_body(
          "nap",
          list(
            seconds = 1
          )
        )
      ),
      front
    )
  }

  first <- call_nap()
  second <- call_nap()
  queued <- length(
    front$pool$waiting
  )
  first <- wait_for(
    first
  )
  second <- wait_for(
    second
  )

  expect_identical(
    queued,
    1L
  )
  expect_identical(
    c(
      tool_text(
        first
      ),
      tool_text(
        second
      )
    ),
    c(
      "Done.",
      "Done."
    )
  )
  expect_identical(
    c(
      front$pool$in_flight,
      length(
        front$pool$waiting
      )
    ),
    c(
      0,
      0
    )
  )
})

test_that("handle_http() replaces a worker that stops", {
  skip_if_not_installed(
    "mirai"
  )
  local_install(
    local_tool_package(
      tools = c(
        "#' Quit",
        "#'",
        "#' Stops R.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "stop_r <- function() {",
        "  quit(save = \"no\", status = 1)",
        "}",
        "",
        "#' Who am I",
        "#'",
        "#' Gives the process ID of the R process that runs the tool.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "whoami <- function() {",
        "  as.character(Sys.getpid())",
        "}"
      )
    )
  )
  withr::defer(
    unloadNamespace(
      "runlog"
    )
  )
  local_workers(
    1,
    "runlog"
  )
  front <- worker_front(
    timeout = 10,
    queue = 0
  )
  call_tool_over_http <- function(name) {
    wait_for(
      handle_http(
        http_request(
          tool_call_body(
            name
          )
        ),
        front
      )
    )
  }

  stopped <- tool_text(
    call_tool_over_http(
      "whoami"
    )
  )
  call_tool_over_http(
    "stop_r"
  )
  response <- call_tool_over_http(
    "whoami"
  )

  expect_match(
    tool_text(
      response
    ),
    "^[0-9]+$"
  )
  expect_false(
    identical(
      tool_text(
        response
      ),
      stopped
    )
  )
})

test_that("handle_http() replaces a worker that a task stops", {
  skip_if_not_installed(
    "mirai"
  )
  local_install(
    local_tool_package(
      tools = c(
        "#' Quit",
        "#'",
        "#' Stops R.",
        "#'",
        "#' @mcpTool",
        "#' @mcpTask optional",
        "#' @mcpReturns text",
        "stop_r <- function() {",
        "  quit(save = \"no\", status = 1)",
        "}",
        "",
        "#' Who am I",
        "#'",
        "#' Gives the process ID of the R process that runs the tool.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "whoami <- function() {",
        "  as.character(Sys.getpid())",
        "}"
      )
    )
  )
  withr::defer(
    unloadNamespace(
      "runlog"
    )
  )
  local_workers(
    1,
    "runlog"
  )
  front <- worker_front(
    timeout = 10,
    queue = 1
  )

  front_respond(
    '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"stop_r","task":{}}}',
    front,
    new_peer(
      "s1"
    )
  )
  response <- wait_for(
    handle_http(
      http_request(
        tool_call_body(
          "whoami"
        )
      ),
      front
    )
  )

  expect_match(
    tool_text(
      response
    ),
    "^[0-9]+$"
  )
})

test_that("the worker pool reads the fields of a message by their exact names", {
  pool <- new_pool(
    "runlog",
    1,
    60,
    1
  )
  pool$in_flight <- 1
  pool$waiting <- list(
    function() {
      NULL
    }
  )
  answer <- function(
    ...
  ) {
    jsonlite::fromJSON(
      handle_http(
        http_request(
          as.character(
            json_line(
              list(
                jsonrpc = "2.0",
                ...,
                params = list(
                  name = "whoami"
                )
              )
            )
          )
        ),
        new_front(
          pool = pool
        )
      )$body
    )
  }

  expect_identical(
    answer(
      id = 1,
      methodx = "tools/call"
    )$error$code,
    -32600L
  )
  expect_null(
    answer(
      idx = 9,
      method = "tools/call"
    )$id
  )
})

test_that("is_worker_call() hands the calls that run package code to the workers", {
  expect_identical(
    vapply(
      c(
        "tools/call",
        "resources/read",
        "prompts/get",
        "completion/complete",
        "prompts/list"
      ),
      function(method) {
        is_worker_call(
          list(
            jsonrpc = "2.0",
            id = 1,
            method = method
          )
        )
      },
      logical(1),
      USE.NAMES = FALSE
    ),
    c(
      TRUE,
      TRUE,
      TRUE,
      TRUE,
      FALSE
    )
  )
})

test_that("a task holds a worker of the pool until it ends", {
  local_mocked_bindings(
    in_worker = function(
      message,
      package,
      server,
      timeout,
      call
    ) {
      mirai::mirai(
        Sys.sleep(
          0.5
        )
      )
    }
  )
  pool <- new_pool(
    "runlog",
    1,
    60,
    8
  )
  next_call <- FALSE
  front <- new_front()
  call <- new_call(
    front,
    list(),
    new_peer()
  )
  handle <- pool_task(
    pool,
    "",
    NULL,
    call
  )
  open_calls <- length(
    front$calls
  )
  pool$waiting <- list(
    function() {
      next_call <<- TRUE
    }
  )

  expect_identical(
    pool$in_flight,
    1
  )
  wait_for(
    promises::as.promise(
      handle
    )
  )
  later::run_now(
    0.5
  )
  expect_identical(
    c(
      pool$in_flight,
      next_call,
      open_calls,
      length(
        front$calls
      )
    ),
    c(
      0,
      1,
      1,
      0
    )
  )
})

test_that("a task whose worker stops closes its call without waiting for an end marker", {
  local_mocked_bindings(
    in_worker = function(
      message,
      package,
      server,
      timeout,
      call
    ) {
      mirai::mirai(
        stop(
          "boom"
        )
      )
    }
  )
  pool <- new_pool(
    "runlog",
    1,
    60,
    8
  )
  front <- new_front()
  front$channel <- new_channel()
  withr::defer(
    close(
      front$channel$socket
    )
  )
  call <- new_call(
    front,
    list(),
    new_peer()
  )
  handle <- pool_task(
    pool,
    "",
    NULL,
    call
  )

  wait_for(
    promises::as.promise(
      handle
    )
  )
  later::run_now(
    0.2
  )

  expect_identical(
    c(
      pool$in_flight,
      length(
        front$calls
      )
    ),
    c(
      0,
      0
    )
  )
})
