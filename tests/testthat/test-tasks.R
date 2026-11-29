tool_registry <- function(
  support = "optional"
) {
  list(
    totals = list(
      fun = "totals",
      tool = list(
        name = "totals",
        execution = if (!is.null(support)) {
          list(
            taskSupport = support
          )
        }
      ),
      returns = "text"
    )
  )
}

task_call <- function(
  ttl = NULL
) {
  list(
    jsonrpc = "2.0",
    id = 1,
    method = "tools/call",
    params = list(
      name = "totals",
      task = Filter(
        Negate(
          is.null
        ),
        list(
          ttl = ttl
        )
      )
    )
  )
}

done <- function(
  body = list(
    result = list(
      content = list(
        list(
          type = "text",
          text = "12 runs"
        )
      ),
      isError = FALSE
    )
  )
) {
  rpc_response(
    1,
    body
  )
}

resolved_store <- function(
  value = done(),
  running = 8
) {
  new_task_store(
    start = function(text, call) {
      list(
        data = value
      )
    },
    wait = function(handle, then) {
      then()
    },
    running = running
  )
}

create_task <- function(
  store,
  ttl = NULL,
  registry = tool_registry()
) {
  task_response(
    task_call(
      ttl
    ),
    json_line(
      task_call(
        ttl
      )
    ),
    registry,
    store
  )
}

task_request <- function(
  store,
  method,
  task_id,
  scope = NULL
) {
  task_response(
    list(
      jsonrpc = "2.0",
      id = 2,
      method = method,
      params = list(
        taskId = task_id
      )
    ),
    "",
    tool_registry(),
    store,
    scope = scope
  )
}

test_that("a tool call with a task creates a working task and starts the call", {
  started <- NULL
  store <- new_task_store(
    start = function(text, call) {
      started <<- text
      list(
        data = done()
      )
    },
    wait = function(handle, then) {
      then()
    }
  )

  task <- create_task(
    store,
    60000
  )$result$task

  expect_identical(
    task$status,
    "working"
  )
  expect_match(
    task$taskId,
    "^[0-9a-f]{32}$"
  )
  expect_identical(
    task[c(
      "ttl",
      "pollInterval"
    )],
    list(
      ttl = 60000,
      pollInterval = 1000
    )
  )
  expect_match(
    c(
      task$createdAt,
      task$lastUpdatedAt
    ),
    "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$"
  )
  expect_identical(
    started,
    json_line(
      task_call(
        60000
      )
    )
  )
})

test_that("the ttl of a task is the one asked, at most an hour", {
  store <- resolved_store()

  expect_identical(
    c(
      create_task(
        store
      )$result$task$ttl,
      create_task(
        store,
        7200000
      )$result$task$ttl
    ),
    c(
      3600000,
      3600000
    )
  )
})

test_that("a tool that does not run as a task refuses a call with a task", {
  refusal <- list(
    code = -32601,
    message = "Tool `totals` does not run as a task."
  )

  expect_equal(
    create_task(
      resolved_store(),
      registry = tool_registry(
        NULL
      )
    )$error,
    refusal
  )
  expect_equal(
    create_task(
      resolved_store(),
      registry = tool_registry(
        "forbidden"
      )
    )$error,
    refusal
  )
})

test_that("a call with a task to an unknown tool is left to the tool call", {
  expect_null(
    create_task(
      resolved_store(),
      registry = list()
    )
  )
})

test_that("tasks/get tells whether a task completed or failed", {
  status <- function(
    value
  ) {
    store <- resolved_store(
      value
    )
    result <- task_request(
      store,
      "tasks/get",
      create_task(
        store
      )$result$task$taskId
    )$result
    list(
      status = result$status,
      statusMessage = result$statusMessage
    )
  }

  expect_equal(
    status(
      done()
    ),
    list(
      status = "completed",
      statusMessage = NULL
    )
  )
  expect_equal(
    status(
      done(
        list(
          result = list(
            content = list(
              list(
                type = "text",
                text = "No runs today."
              )
            ),
            isError = TRUE
          )
        )
      )
    ),
    list(
      status = "failed",
      statusMessage = "No runs today."
    )
  )
  expect_equal(
    status(
      done(
        rpc_error(
          -32602,
          "Unknown tool: totals"
        )
      )
    ),
    list(
      status = "failed",
      statusMessage = "Unknown tool: totals"
    )
  )
  expect_equal(
    status(
      structure(
        "boom",
        class = c(
          "errorValue",
          "try-error"
        )
      )
    ),
    list(
      status = "failed",
      statusMessage = "The worker running the tool stopped: boom"
    )
  )
})

test_that("tasks/result sends the result of the call, tied to its task", {
  store <- resolved_store()
  id <- create_task(
    store
  )$result$task$taskId

  expect_equal(
    task_request(
      store,
      "tasks/result",
      id
    ),
    list(
      jsonrpc = "2.0",
      id = 2,
      result = list(
        content = list(
          list(
            type = "text",
            text = "12 runs"
          )
        ),
        isError = FALSE,
        `_meta` = list(
          "io.modelcontextprotocol/related-task" = list(
            taskId = id
          )
        )
      )
    )
  )
})

test_that("tasks/result sends the error of a call that ended in a JSON-RPC error", {
  store <- resolved_store(
    done(
      rpc_error(
        -32602,
        "Unknown tool: totals"
      )
    )
  )

  expect_equal(
    task_request(
      store,
      "tasks/result",
      create_task(
        store
      )$result$task$taskId
    )$error,
    list(
      code = -32602,
      message = "Unknown tool: totals"
    )
  )
})

test_that("tasks/result waits for a task that is still working", {
  store <- new_task_store(
    start = function(text, call) {
      mirai::mirai(
        {
          Sys.sleep(
            0.5
          )
          list(
            jsonrpc = "2.0",
            id = 1,
            result = list(
              content = list(),
              isError = FALSE
            )
          )
        }
      )
    },
    wait = wait_promise
  )
  id <- create_task(
    store
  )$result$task$taskId

  expect_false(
    wait_for(
      task_request(
        store,
        "tasks/result",
        id
      )
    )$result$isError
  )
  expect_identical(
    task_request(
      store,
      "tasks/get",
      id
    )$result$status,
    "completed"
  )
})

test_that("tasks/cancel stops a working task, which stays cancelled", {
  store <- new_task_store(
    start = function(text, call) {
      mirai::mirai(
        Sys.sleep(
          10
        )
      )
    },
    wait = wait_promise
  )
  id <- create_task(
    store
  )$result$task$taskId

  expect_identical(
    task_request(
      store,
      "tasks/cancel",
      id
    )$result$status,
    "cancelled"
  )
  expect_identical(
    task_request(
      store,
      "tasks/get",
      id
    )$result$status,
    "cancelled"
  )
  expect_equal(
    task_request(
      store,
      "tasks/result",
      id
    )$error,
    list(
      code = -32603,
      message = "The task was cancelled."
    )
  )
})

test_that("tasks/cancel refuses a task that has ended", {
  store <- resolved_store()

  expect_equal(
    task_request(
      store,
      "tasks/cancel",
      create_task(
        store
      )$result$task$taskId
    )$error,
    list(
      code = -32602,
      message = "Cannot cancel task: already in terminal status 'completed'"
    )
  )
})

test_that("an unknown or expired task is not found", {
  store <- resolved_store()
  id <- create_task(
    store
  )$result$task$taskId
  store$tasks[[id]]$created <- Sys.time() - 7200
  not_found <- list(
    code = -32602,
    message = "Failed to retrieve task: Task not found"
  )

  for (method in c("tasks/get", "tasks/result", "tasks/cancel")) {
    expect_equal(
      task_request(
        store,
        method,
        "nope"
      )$error,
      not_found
    )
  }
  expect_equal(
    task_request(
      store,
      "tasks/get",
      id
    )$error,
    not_found
  )
})

test_that("a task beyond the tasks that may run at once is refused", {
  expect_equal(
    create_task(
      resolved_store(
        running = 0
      )
    )$error,
    list(
      code = -32603,
      message = "Too many tasks running: retry later."
    )
  )
})

test_that("task_response() leaves the other requests alone", {
  store <- resolved_store()

  expect_null(
    task_response(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "totals"
        )
      ),
      "",
      tool_registry(),
      store
    )
  )
  expect_null(
    task_response(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "prompts/list"
      ),
      "",
      tool_registry(),
      store
    )
  )
  expect_null(
    task_response(
      "tasks/get",
      "",
      tool_registry(),
      store
    )
  )
  expect_null(
    task_response(
      task_call(),
      "",
      tool_registry(),
      NULL
    )
  )
})

test_that("a task waits with a promise", {
  expect_identical(
    wait_for(
      wait_promise(
        mirai::mirai(
          1
        ),
        function() {
          "done"
        }
      )
    ),
    "done"
  )
})

test_that("an expired task that still runs is stopped", {
  handle <- mirai::mirai(
    Sys.sleep(
      10
    )
  )
  store <- new_task_store(
    start = function(text, call) {
      handle
    },
    wait = wait_promise
  )
  id <- create_task(
    store
  )$result$task$taskId
  store$tasks[[id]]$created <- Sys.time() - 7200

  expect_equal(
    task_request(
      store,
      "tasks/get",
      id
    )$error$code,
    -32602
  )
  expect_false(
    mirai::unresolved(
      handle
    )
  )
})

test_that("a task waiting with a promise goes on when its call fails", {
  expect_identical(
    wait_for(
      wait_promise(
        mirai::mirai(
          stop(
            "boom"
          )
        ),
        function() {
          "done"
        }
      )
    ),
    "done"
  )
})

session_task <- function(
  store,
  scope
) {
  task_response(
    task_call(),
    json_line(
      task_call()
    ),
    tool_registry(),
    store,
    scope = scope
  )$result$task$taskId
}

list_tasks <- function(
  store,
  scope,
  params = NULL
) {
  task_response(
    Filter(
      Negate(
        is.null
      ),
      list(
        jsonrpc = "2.0",
        id = 3,
        method = "tasks/list",
        params = params
      )
    ),
    "",
    tool_registry(),
    store,
    scope = scope
  )
}

test_that("a task belongs to the session that created it", {
  store <- resolved_store()
  id <- session_task(
    store,
    "s1"
  )
  status_in <- function(scope) {
    response <- task_request(
      store,
      "tasks/get",
      id,
      scope
    )
    if (is.null(response$error)) {
      response$result$status
    } else {
      response$error$message
    }
  }

  expect_identical(
    c(
      status_in(
        "s1"
      ),
      status_in(
        "s2"
      ),
      status_in(
        NULL
      )
    ),
    c(
      "completed",
      "Failed to retrieve task: Task not found",
      "Failed to retrieve task: Task not found"
    )
  )
})

test_that("tasks/list lists the tasks of the session, oldest first, by pages of 100", {
  store <- resolved_store()
  ids <- vapply(
    1:101,
    function(i) {
      session_task(
        store,
        "s1"
      )
    },
    ""
  )
  other <- session_task(
    store,
    "s2"
  )

  first <- list_tasks(
    store,
    "s1"
  )
  second <- list_tasks(
    store,
    "s1",
    list(
      cursor = first$result$nextCursor
    )
  )

  expect_identical(
    vapply(
      c(
        first$result$tasks,
        second$result$tasks
      ),
      `[[`,
      "",
      "taskId"
    ),
    ids
  )
  expect_identical(
    first$result$nextCursor,
    ids[[100]]
  )
  expect_null(
    second$result$nextCursor
  )
  expect_identical(
    first$result$tasks[[1]][c(
      "status",
      "ttl"
    )],
    list(
      status = "completed",
      ttl = 3600000
    )
  )
  expect_identical(
    list_tasks(
      store,
      "s2"
    )$result$tasks[[1]]$taskId,
    other
  )
})

test_that("tasks/list refuses a cursor it did not give, and a request without session", {
  store <- resolved_store()
  other <- session_task(
    store,
    "s2"
  )

  expect_identical(
    list(
      list_tasks(
        store,
        "s1",
        list(
          cursor = other
        )
      )$error,
      list_tasks(
        store,
        "s1",
        list(
          cursor = 1
        )
      )$error$code,
      list_tasks(
        store,
        NULL
      )$error,
      list_tasks(
        store,
        "s1",
        "none"
      )$result$tasks
    ),
    list(
      list(
        code = -32602,
        message = "Invalid cursor"
      ),
      -32602,
      list(
        code = -32603,
        message = "The server lists the tasks of a session, and this request has none."
      ),
      list()
    )
  )
})

test_that("front_respond() ties the tasks to the client that sends the request", {
  front <- new_front(
    registry = tool_registry(),
    tasks = resolved_store()
  )
  respond_in <- function(message, scope) {
    front_respond(
      as.character(
        json_line(
          message
        )
      ),
      front,
      new_peer(
        scope
      )
    )
  }

  id <- respond_in(
    task_call(),
    "s1"
  )$result$task$taskId
  listed <- function(scope) {
    vapply(
      respond_in(
        list(
          jsonrpc = "2.0",
          id = 2,
          method = "tasks/list"
        ),
        scope
      )$result$tasks,
      `[[`,
      "",
      "taskId"
    )
  }

  expect_identical(
    listed(
      "s1"
    ),
    id
  )
  expect_identical(
    listed(
      "s2"
    ),
    character()
  )
})

related_task <- function(
  id
) {
  list(
    "io.modelcontextprotocol/related-task" = list(
      taskId = id
    )
  )
}

test_that("a task sends the progress and the logs of its worker to its session, with the ID of the task", {
  front <- new_front()
  sent <- list()
  front$calls$k1 <- list2env(
    list(
      task = "t1",
      token = "p1",
      session = list2env(
        list(
          notify = function(message) {
            sent[[length(sent) + 1]] <<- message
          }
        )
      ),
      send = function(message) {
        stop(
          "The stream of the POST is closed."
        )
      }
    )
  )
  front$calls$k2 <- list2env(
    list(
      task = "t2",
      session = new.env()
    )
  )

  forward_message(
    front,
    '{"key":"k1","method":"notifications/progress","params":{"progress":1}}'
  )
  forward_message(
    front,
    '{"key":"k1","method":"notifications/message","params":{"level":"info","data":"Reading."}}'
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
          `_meta` = related_task(
            "t1"
          )
        )
      ),
      list(
        jsonrpc = "2.0",
        method = "notifications/message",
        params = list(
          level = "info",
          data = "Reading.",
          `_meta` = related_task(
            "t1"
          )
        )
      )
    )
  )
  expect_no_error(
    forward_message(
      front,
      '{"key":"k2","method":"notifications/message","params":{"level":"info","data":"Reading."}}'
    )
  )
})

test_that("a task tells its session its status once its worker ends", {
  sent <- list()
  call <- list2env(
    list(
      session = list2env(
        list(
          notify = function(message) {
            sent[[length(sent) + 1]] <<- message
          }
        )
      )
    )
  )
  finish <- NULL
  store <- new_task_store(
    start = function(text, call) {
      list(
        data = done()
      )
    },
    wait = function(handle, then) {
      finish <<- then
    }
  )

  id <- task_response(
    task_call(),
    json_line(
      task_call()
    ),
    tool_registry(),
    store,
    call
  )$result$task$taskId
  before <- length(
    sent
  )
  finish()

  expect_identical(
    call$task,
    id
  )
  expect_identical(
    before,
    0L
  )
  expect_identical(
    sent,
    list(
      list(
        jsonrpc = "2.0",
        method = "notifications/tasks/status",
        params = task_view(
          store$tasks[[id]]
        )
      )
    )
  )
  expect_identical(
    sent[[1]]$params$status,
    "completed"
  )
})

test_that("a task run by a worker sends its progress, then its status, to the session that created it", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Laps",
        "#'",
        "#' Counts the laps of a run, telling how far it got.",
        "#'",
        "#' @mcpTool",
        "#' @mcpTask optional",
        "#' @mcpReturns text",
        "count_laps <- function() {",
        "  mordew::report_progress(1, 2)",
        "  Sys.sleep(0.2)",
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
  session <- list2env(
    list(
      notify = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )

  id <- front_respond(
    '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"count_laps","task":{},"_meta":{"progressToken":"p1"}}}',
    front,
    new_peer(
      "s1",
      session = session
    )
  )$result$task$taskId
  deadline <- Sys.time() + 10
  while (length(sent) < 2 && Sys.time() < deadline) {
    later::run_now(
      0.1
    )
  }

  expect_identical(
    sent[[1]],
    list(
      jsonrpc = "2.0",
      method = "notifications/progress",
      params = list(
        progressToken = "p1",
        progress = 1L,
        total = 2L,
        `_meta` = related_task(
          id
        )
      )
    )
  )
  expect_identical(
    sent[[2]][c(
      "method",
      "params"
    )],
    list(
      method = "notifications/tasks/status",
      params = task_view(
        front$tasks$tasks[[id]]
      )
    )
  )
  expect_identical(
    sent[[2]]$params$status,
    "completed"
  )
})
