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
    start = function(message, call) {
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
  registry = tool_registry(),
  scope = NULL
) {
  start_task(
    task_call(
      ttl
    ),
    registry,
    store,
    list(
      scope = scope
    )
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
    store,
    scope
  )
}

test_that("a task id carries the name of the replica", {
  store <- new_task_store(
    start = function(message, call) {
      list(
        data = done()
      )
    },
    wait = function(handle, then) {
      then()
    },
    replica = "replica1"
  )

  expect_match(
    create_task(
      store
    )$result$task$taskId,
    "^replica1[.][0-9a-f]{32}$"
  )
})

test_that("a tool call with a task creates a working task and starts the call", {
  started <- NULL
  store <- new_task_store(
    start = function(message, call) {
      started <<- message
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
    task_call(
      60000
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

test_that("a 2025-11-25 task whose tool asks the client with ask() fails", {
  store <- resolved_store(
    done(
      input_needed(
        list(
          requests = list(
            colour = input_roots()
          )
        )
      )
    )
  )

  expect_equal(
    task_request(
      store,
      "tasks/get",
      create_task(
        store
      )$result$task$taskId
    )$result[c(
      "status",
      "statusMessage"
    )],
    list(
      status = "failed",
      statusMessage = "A task of a 2025-11-25 client cannot ask the client with ask()."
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
    start = function(message, call) {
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
    start = function(message, call) {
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

test_that("start_task() leaves a call without a task, and task_response() the other requests", {
  store <- resolved_store()

  expect_null(
    start_task(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "totals"
        )
      ),
      tool_registry(),
      store,
      list()
    )
  )
  expect_null(
    task_response(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "prompts/list"
      ),
      store,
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
    start = function(message, call) {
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

test_that("a task is stopped when its time to live ends, with no request about tasks", {
  handle <- mirai::mirai(
    Sys.sleep(
      10
    )
  )
  store <- new_task_store(
    start = function(message, call) {
      handle
    },
    wait = wait_promise
  )
  id <- create_task(
    store,
    ttl = 500
  )$result$task$taskId

  deadline <- Sys.time() + 5
  while (!is.null(store$tasks[[id]]) && Sys.time() < deadline) {
    later::run_now(
      0.1
    )
  }

  expect_null(
    store$tasks[[id]]
  )
  expect_false(
    mirai::unresolved(
      handle
    )
  )
})

test_that("forget_sessions() stops the tasks of the sessions it ends, and forgets them", {
  store <- new_task_store(
    start = function(message, call) {
      mirai::mirai(
        Sys.sleep(
          10
        )
      )
    },
    wait = wait_promise
  )
  ended <- create_task(
    store,
    scope = "s1"
  )$result$task$taskId
  kept <- create_task(
    store,
    scope = "s2"
  )$result$task$taskId
  handles <- lapply(
    store$tasks,
    `[[`,
    "handle"
  )
  withr::defer(
    lapply(
      handles,
      mirai::stop_mirai
    )
  )
  front <- list2env(
    list(
      sessions = list(
        s1 = new.env()
      ),
      calls = list(),
      tasks = store
    )
  )

  forget_sessions(
    front,
    "s1"
  )

  expect_identical(
    names(
      store$tasks
    ),
    kept
  )
  expect_identical(
    vapply(
      handles,
      mirai::unresolved,
      logical(1)
    ),
    stats::setNames(
      c(
        FALSE,
        TRUE
      ),
      c(
        ended,
        kept
      )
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
  create_task(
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
    store,
    scope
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
      )$error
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
      )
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
    start = function(message, call) {
      list(
        data = done()
      )
    },
    wait = function(handle, then) {
      finish <<- then
    }
  )

  id <- start_task(
    task_call(),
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

local_task_front <- function(
  env = parent.frame()
) {
  local_dev_package(
    local_tool_package(
      env,
      tools = c(
        "#' Laps",
        "#'",
        "#' Counts the laps of a run.",
        "#'",
        "#' @mcpTool",
        "#' @mcpTask optional",
        "#' @mcpReturns text",
        "count_laps <- function() {",
        "  \"2 laps\"",
        "}"
      )
    ),
    env = env
  )
  answer <- done()
  local_mocked_bindings(
    in_worker = function(
      message,
      package,
      server,
      timeout,
      call
    ) {
      mirai::mirai(
        answer,
        answer = answer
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

answered_task <- function(
  front,
  peer
) {
  id <- front_respond(
    '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"count_laps","task":{}}}',
    front,
    peer
  )$result$task$taskId
  wait_for(
    promises::as.promise(
      front$tasks$tasks[[id]]$handle
    )
  )
  front$tasks$tasks[[id]]
}

task_message <- function(
  id,
  method
) {
  paste0(
    '{"jsonrpc":"2.0","id":2,"method":"',
    method,
    '","params":{"taskId":"',
    id,
    '"}}'
  )
}

test_that("a task stays working until the end marker of its worker, and tells its status after the notifications read before that marker", {
  skip_if_not_installed(
    "processx"
  )
  front <- local_task_front()
  sent <- list()
  peer <- new_peer(
    "s1",
    session = list2env(
      list(
        notify = function(message) {
          sent[[length(sent) + 1]] <<- message
        }
      )
    )
  )
  task <- answered_task(
    front,
    peer
  )
  status <- front_respond(
    task_message(
      task$id,
      "tasks/get"
    ),
    front,
    peer
  )$result$status
  told <- length(
    sent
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

  for (text in c(
    paste0(
      '{"key":"',
      task$call$key,
      '","method":"notifications/message","params":{"level":"warning","data":"Reading the laps."}}'
    ),
    paste0(
      '{"key":"',
      task$call$key,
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
  deadline <- Sys.time() + 3
  while (length(sent) < 2 && Sys.time() < deadline) {
    later::run_now(
      0.1
    )
  }

  expect_identical(
    status,
    "working"
  )
  expect_identical(
    told,
    0L
  )
  expect_identical(
    lapply(
      sent,
      `[[`,
      "method"
    ),
    list(
      "notifications/message",
      "notifications/tasks/status"
    )
  )
  expect_identical(
    task$status,
    "completed"
  )
})

test_that("tasks/result of a task whose worker sends no end marker answers one second after that worker", {
  skip_if_not_installed(
    "processx"
  )
  front <- local_task_front()
  peer <- new_peer(
    "s1"
  )
  task <- answered_task(
    front,
    peer
  )
  started <- Sys.time()

  response <- wait_for(
    front_respond(
      task_message(
        task$id,
        "tasks/result"
      ),
      front,
      peer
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
    0.5
  )
  expect_identical(
    response$result$content[[1]]$text,
    "12 runs"
  )
})

modern_task_front <- function(
  store = resolved_store(),
  support = "optional",
  env = parent.frame()
) {
  envir <- new.env()
  envir$totals <- function() {
    "12 runs"
  }
  in_process_front(
    runlog_server,
    tool_registry(
      support
    ),
    envir = envir,
    env = env,
    tasks = store
  )
}

modern_task <- function(
  front,
  method,
  params,
  meta = tasks_meta
) {
  answered(
    modern_request(
      method,
      params,
      meta
    ),
    front
  )
}

task_params <- function(
  id
) {
  paste0(
    '"taskId":"',
    id,
    '",'
  )
}

test_that("a 2026-07-28 call to a task tool creates a task when the client declares the extension, and ignores params.task", {
  created <- modern_task(
    modern_task_front(),
    "tools/call",
    '"name":"totals","task":{"ttl":5},'
  )$result

  expect_identical(
    names(
      created
    ),
    c(
      "resultType",
      "taskId",
      "status",
      "createdAt",
      "lastUpdatedAt",
      "ttlMs",
      "pollIntervalMs",
      "_meta"
    )
  )
  expect_identical(
    created[c(
      "resultType",
      "status",
      "ttlMs",
      "pollIntervalMs"
    )],
    list(
      resultType = "task",
      status = "working",
      ttlMs = 3600000,
      pollIntervalMs = 1000
    )
  )
})

test_that("2026-07-28 tasks/get gives the result of a completed task, even a tool error, and the error of a failed one", {
  outcome <- function(value) {
    front <- modern_task_front(
      resolved_store(
        value
      )
    )
    id <- modern_task(
      front,
      "tools/call",
      '"name":"totals",'
    )$result$taskId
    result <- modern_task(
      front,
      "tasks/get",
      task_params(
        id
      )
    )$result
    result[setdiff(
      names(
        result
      ),
      c(
        "taskId",
        "createdAt",
        "lastUpdatedAt",
        "ttlMs",
        "pollIntervalMs",
        "_meta"
      )
    )]
  }
  tool_error <- list(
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

  expect_identical(
    outcome(
      done()
    ),
    list(
      status = "completed",
      result = done()$result,
      resultType = "complete"
    )
  )
  expect_identical(
    outcome(
      done(
        tool_error
      )
    ),
    list(
      status = "completed",
      result = tool_error$result,
      resultType = "complete"
    )
  )
  expect_identical(
    outcome(
      done(
        rpc_error(
          -32602,
          "Unknown tool: totals"
        )
      )
    ),
    list(
      status = "failed",
      statusMessage = "Unknown tool: totals",
      error = list(
        code = -32602,
        message = "Unknown tool: totals"
      ),
      resultType = "complete"
    )
  )
})

test_that("2026-07-28 tasks/cancel stops a working task, and tasks/cancel and tasks/update answer an empty acknowledgement", {
  front <- modern_task_front(
    new_task_store(
      start = function(message, call) {
        mirai::mirai(
          Sys.sleep(
            10
          )
        )
      },
      wait = wait_promise
    )
  )
  id <- modern_task(
    front,
    "tools/call",
    '"name":"totals",'
  )$result$taskId
  acknowledged <- paste0(
    '{"jsonrpc":"2.0","id":1,"result":{"resultType":"complete",',
    identity_meta,
    "}}"
  )
  answer <- function(method) {
    front_text(
      modern_request(
        method,
        task_params(
          id
        ),
        tasks_meta
      ),
      front
    )
  }

  expect_identical(
    answer(
      "tasks/update"
    ),
    acknowledged
  )
  expect_identical(
    answer(
      "tasks/cancel"
    ),
    acknowledged
  )
  expect_identical(
    modern_task(
      front,
      "tasks/get",
      task_params(
        id
      )
    )$result$status,
    "cancelled"
  )
  expect_identical(
    answer(
      "tasks/cancel"
    ),
    acknowledged
  )
})

test_that("2026-07-28 task requests on an unknown task get -32602", {
  for (method in c(
    "tasks/get",
    "tasks/update",
    "tasks/cancel"
  )) {
    expect_identical(
      modern_task(
        modern_task_front(),
        method,
        task_params(
          "nope"
        )
      )$error,
      list(
        code = -32602,
        message = "Failed to retrieve task: Task not found"
      )
    )
  }
})

test_that("a 2026-07-28 client without the extension gets -32021 for the task requests and for a tool that requires a task, and runs the others at once", {
  missing <- paste0(
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32021,',
    '"message":"This request needs the io.modelcontextprotocol/tasks extension, which the client did not declare.",',
    '"data":{"requiredCapabilities":{"extensions":{"io.modelcontextprotocol/tasks":{}}}}}}'
  )
  front <- modern_task_front(
    support = "required"
  )

  for (request in list(
    c(
      "tools/call",
      '"name":"totals",'
    ),
    c(
      "tasks/get",
      task_params(
        "nope"
      )
    ),
    c(
      "tasks/update",
      task_params(
        "nope"
      )
    ),
    c(
      "tasks/cancel",
      task_params(
        "nope"
      )
    )
  )) {
    expect_identical(
      front_text(
        modern_request(
          request[[1]],
          request[[2]]
        ),
        front
      ),
      missing
    )
  }
  expect_identical(
    modern_task(
      modern_task_front(),
      "tools/call",
      '"name":"totals",',
      modern_meta
    )$result$content[[1]]$text,
    "12 runs"
  )
})

test_that("2026-07-28 tools/list leaves out the execution field of 2025-11-25", {
  expect_identical(
    modern_task(
      modern_task_front(),
      "tools/list",
      ""
    )$result$tools,
    list(
      list(
        name = "totals"
      )
    )
  )
})

page_meta <- '"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{"elicitation":{"url":{}},"extensions":{"io.modelcontextprotocol/tasks":{}}}'

page_needed <- done(
  list(
    error = list(
      code = -32042,
      message = "This request requires more information.",
      data = list(
        elicitations = list(
          list(
            mode = "url",
            elicitationId = "runlog-key",
            url = "https://runlog.example/key",
            message = "Give runlog your API key."
          )
        )
      )
    )
  )
)

sequence_store <- function(
  values
) {
  started <- 0
  new_task_store(
    start = function(message, call) {
      started <<- started + 1
      list(
        data = values[[started]]
      )
    },
    wait = function(handle, then) {
      then()
    }
  )
}

page_task <- function(
  values,
  meta = page_meta,
  store = sequence_store(
    values
  )
) {
  front <- modern_task_front(
    store
  )
  id <- modern_task(
    front,
    "tools/call",
    '"name":"totals",',
    meta
  )$result$taskId
  list(
    get = function() {
      modern_task(
        front,
        "tasks/get",
        task_params(
          id
        ),
        meta
      )$result
    },
    send = function(method, key = "", action = "") {
      modern_task(
        front,
        method,
        paste0(
          task_params(
            id
          ),
          '"inputResponses":{"',
          key,
          '":{"action":"',
          action,
          '"}},'
        ),
        meta
      )
    }
  )
}

test_that("a 2026-07-28 task that needs a web page asks for it in tasks/get, and runs the tool again once tasks/update accepts it", {
  task <- page_task(
    list(
      page_needed,
      page_needed,
      done()
    )
  )

  expect_identical(
    task$get()[c(
      "status",
      "inputRequests"
    )],
    list(
      status = "input_required",
      inputRequests = list(
        "runlog-key-1" = list(
          method = "elicitation/create",
          params = list(
            mode = "url",
            message = "Give runlog your API key.",
            url = "https://runlog.example/key"
          )
        )
      )
    )
  )
  task$send(
    "tasks/update",
    "other-key",
    "accept"
  )
  expect_identical(
    names(
      task$get()$inputRequests
    ),
    "runlog-key-1"
  )
  task$send(
    "tasks/update",
    "runlog-key-1",
    "accept"
  )
  expect_identical(
    names(
      task$get()$inputRequests
    ),
    "runlog-key-2"
  )
  task$send(
    "tasks/update",
    "runlog-key-2",
    "accept"
  )
  expect_identical(
    task$get()[c(
      "status",
      "result"
    )],
    list(
      status = "completed",
      result = done()$result
    )
  )
})

test_that("a 2026-07-28 task that needs a web page ends with a tool error when the user declines, and stops when cancelled", {
  declined <- page_task(
    list(
      page_needed
    )
  )
  declined$send(
    "tasks/update",
    "runlog-key-1",
    "decline"
  )
  cancelled <- page_task(
    list(
      page_needed
    )
  )
  cancelled$get()
  cancelled$send(
    "tasks/cancel"
  )

  expect_identical(
    declined$get()[c(
      "status",
      "result"
    )],
    list(
      status = "completed",
      result = error_result(
        "The user did not open the web page this request needs."
      )
    )
  )
  expect_identical(
    cancelled$get()$status,
    "cancelled"
  )
})

test_that("a 2026-07-28 task that needs a web page fails with -32021 for a client that cannot open one", {
  expect_identical(
    page_task(
      list(
        page_needed
      ),
      tasks_meta
    )$get()[c(
      "status",
      "error"
    )],
    list(
      status = "failed",
      error = list(
        code = -32021,
        message = "This request needs the url mode of elicitation, which the client did not declare.",
        data = list(
          requiredCapabilities = list(
            elicitation = list(
              url = empty_object()
            )
          )
        )
      )
    )
  )
})

test_that("2026-07-28 subscriptions/listen sends the status of the tasks it watches, and needs the tasks extension for them", {
  front <- modern_task_front(
    new_task_store(
      start = function(message, call) {
        mirai::mirai(
          Sys.sleep(
            10
          )
        )
      },
      wait = wait_promise
    )
  )
  id <- modern_task(
    front,
    "tools/call",
    '"name":"totals",'
  )$result$taskId
  sent <- list()
  listen <- function(meta) {
    front_respond(
      modern_request(
        "subscriptions/listen",
        paste0(
          '"notifications":{"taskIds":["',
          id,
          '","nope"]},'
        ),
        meta
      ),
      front,
      new_peer(
        send = function(message) {
          sent[[length(sent) + 1]] <<- message
        }
      )
    )
  }

  expect_identical(
    listen(
      modern_meta
    )$error$code,
    -32021
  )
  listen(
    tasks_meta
  )
  modern_task(
    front,
    "tasks/cancel",
    task_params(
      id
    )
  )

  expect_identical(
    sent[[1]]$params$notifications,
    list(
      taskIds = list(
        id
      )
    )
  )
  expect_identical(
    sent[[2]]$method,
    "notifications/tasks"
  )
  expect_identical(
    sent[[2]]$params[c(
      "taskId",
      "status",
      "_meta"
    )],
    list(
      taskId = id,
      status = "cancelled",
      `_meta` = list(
        "io.modelcontextprotocol/subscriptionId" = 1L
      )
    )
  )
})

test_that("a 2026-07-28 subscription that the client cancels stops sending the status of its tasks", {
  front <- modern_task_front(
    new_task_store(
      start = function(message, call) {
        mirai::mirai(
          Sys.sleep(
            10
          )
        )
      },
      wait = wait_promise
    )
  )
  sent <- list()
  peer <- new_peer(
    "stdio",
    send = function(message) {
      sent[[length(sent) + 1]] <<- message
    }
  )
  ask <- function(method, params) {
    front_respond(
      modern_request(
        method,
        params,
        tasks_meta
      ),
      front,
      peer
    )
  }
  id <- ask(
    "tools/call",
    '"name":"totals",'
  )$result$taskId
  ask(
    "subscriptions/listen",
    paste0(
      '"notifications":{"taskIds":["',
      id,
      '"]},'
    )
  )

  expect_message(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}',
      front,
      peer
    ),
    "Request 1 cancelled."
  )
  ask(
    "tasks/cancel",
    task_params(
      id
    )
  )

  expect_identical(
    vapply(
      sent,
      function(message) {
        message$method
      },
      character(1)
    ),
    "notifications/subscriptions/acknowledged"
  )
})

form_meta <- '"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{"elicitation":{},"extensions":{"io.modelcontextprotocol/tasks":{}}}'

two_questions <- done(
  input_needed(
    list(
      requests = list(
        colour = input_form(
          "Colour?",
          colour = type_string()
        ),
        shoes = input_form(
          "Shoes?",
          model = type_string()
        )
      )
    )
  )
)

test_that("a 2026-07-28 task whose tool asks with ask() waits in input_required until every key is answered, then runs again with the answers", {
  values <- list(
    two_questions,
    done()
  )
  answers <- list()
  task <- page_task(
    values,
    form_meta,
    new_task_store(
      start = function(message, call) {
        answers[length(answers) + 1] <<- list(
          call$answers
        )
        list(
          data = values[[length(answers)]]
        )
      },
      wait = function(handle, then) {
        then()
      }
    )
  )

  first <- task$get()
  task$send(
    "tasks/update",
    "colour",
    "accept"
  )
  second <- task$get()
  task$send(
    "tasks/update",
    "shoes",
    "accept"
  )

  expect_identical(
    list(
      first$status,
      names(
        first$inputRequests
      ),
      second$status,
      names(
        second$inputRequests
      )
    ),
    list(
      "input_required",
      c(
        "colour",
        "shoes"
      ),
      "input_required",
      "shoes"
    )
  )
  expect_identical(
    task$get()[c(
      "status",
      "result"
    )],
    list(
      status = "completed",
      result = done()$result
    )
  )
  expect_identical(
    answers[[2]],
    list(
      colour = list(
        action = "accept"
      ),
      shoes = list(
        action = "accept"
      )
    )
  )
})

test_that("a 2026-07-28 task whose tool asks what the client did not declare fails with -32021", {
  expect_identical(
    page_task(
      list(
        two_questions
      ),
      tasks_meta
    )$get()[c(
      "status",
      "error"
    )],
    list(
      status = "failed",
      error = missing_capability(
        "the form mode of elicitation",
        list(
          elicitation = list(
            form = empty_object()
          )
        )
      )$error
    )
  )
})

test_that("task_payload() adds the task to the _meta that the result already has", {
  expect_identical(
    task_payload(
      list(
        id = "t1",
        status = "completed",
        outcome = list(
          result = list(
            content = list(),
            `_meta` = list(
              "mordew/widget" = "chart"
            )
          )
        )
      )
    )$result[["_meta"]],
    list(
      "mordew/widget" = "chart",
      "io.modelcontextprotocol/related-task" = list(
        taskId = "t1"
      )
    )
  )
})
