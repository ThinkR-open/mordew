new_task_store <- function(
  start,
  wait,
  running = 8,
  max_ttl = 3600000
) {
  list2env(
    list(
      start = start,
      wait = wait,
      running = running,
      max_ttl = max_ttl,
      tasks = list()
    )
  )
}

task_response <- function(
  message,
  text,
  registry,
  store,
  call = NULL,
  scope = call$scope
) {
  if (
    is.null(store) ||
      !is.list(message) ||
      !is.character(message[["method"]])
  ) {
    return(
      NULL
    )
  }
  if (
    is_modern(
      message
    )
  ) {
    return(
      modern_task_response(
        message,
        text,
        registry,
        store,
        call,
        scope
      )
    )
  }
  params <- message[["params"]]
  if (identical(message[["method"]], "tools/call")) {
    entry <- if (is.list(params) && !is.null(params[["task"]])) {
      entry_of(
        registry,
        params[["name"]]
      )
    }
    if (is.null(entry)) {
      return(
        NULL
      )
    }
    return(
      rpc_response(
        message[["id"]],
        new_task(
          store,
          entry,
          message,
          text,
          call,
          scope
        )
      )
    )
  }
  if (
    !message[["method"]] %in%
      c("tasks/get", "tasks/result", "tasks/cancel", "tasks/list")
  ) {
    return(
      NULL
    )
  }
  if (identical(message[["method"]], "tasks/list")) {
    purge_tasks(
      store
    )
    return(
      rpc_response(
        message[["id"]],
        task_list(
          store,
          scope,
          params
        )
      )
    )
  }
  task <- find_task(
    store,
    params,
    scope
  )
  if (is.null(task)) {
    return(
      rpc_response(
        message[["id"]],
        unknown_task()
      )
    )
  }
  body <- switch(
    message[["method"]],
    "tasks/get" = list(
      result = task_view(
        task
      )
    ),
    "tasks/result" = task_result(
      task,
      store
    ),
    "tasks/cancel" = cancel_task(
      task
    )
  )
  if (promises::is.promise(body)) {
    return(
      promises::then(
        body,
        function(body) {
          rpc_response(
            message[["id"]],
            body
          )
        }
      )
    )
  }
  rpc_response(
    message[["id"]],
    body
  )
}

modern_task_response <- function(
  message,
  text,
  registry,
  store,
  call,
  scope
) {
  params <- message[["params"]]
  declared <- tasks_declared(
    client_capabilities(
      message
    )
  )
  if (identical(message[["method"]], "tools/call")) {
    entry <- entry_of(
      registry,
      params[["name"]]
    )
    support <- entry$tool$execution$taskSupport
    if (is.null(support) || (!declared && identical(support, "optional"))) {
      return(
        NULL
      )
    }
    return(
      rpc_response(
        message[["id"]],
        if (declared) {
          new_task(
            store,
            entry,
            message,
            text,
            call,
            scope
          )
        } else {
          missing_tasks()
        }
      )
    )
  }
  if (
    !message[["method"]] %in% c("tasks/get", "tasks/update", "tasks/cancel")
  ) {
    return(
      NULL
    )
  }
  if (!declared) {
    return(
      rpc_response(
        message[["id"]],
        missing_tasks()
      )
    )
  }
  task <- find_task(
    store,
    params,
    scope
  )
  if (is.null(task)) {
    return(
      rpc_response(
        message[["id"]],
        unknown_task()
      )
    )
  }
  if (identical(message[["method"]], "tasks/get")) {
    return(
      rpc_response(
        message[["id"]],
        list(
          result = detailed_task(
            task
          )
        )
      )
    )
  }
  if (identical(message[["method"]], "tasks/update")) {
    answer_task(
      store,
      task,
      params[["inputResponses"]]
    )
  }
  if (
    identical(message[["method"]], "tasks/cancel") &&
      task$status %in% c("working", "input_required")
  ) {
    stop_task(
      task
    )
  }
  rpc_response(
    message[["id"]],
    list(
      result = empty_object()
    )
  )
}

find_task <- function(
  store,
  params,
  scope
) {
  purge_tasks(
    store
  )
  task <- if (is.list(params)) {
    entry_of(
      store$tasks,
      params[["taskId"]]
    )
  }
  if (!is.null(task) && identical(task$scope, scope)) {
    refresh_task(
      task
    )
    task
  }
}

unknown_task <- function() {
  rpc_error(
    -32602,
    "Failed to retrieve task: Task not found"
  )
}

new_task <- function(
  store,
  entry,
  message,
  text,
  call,
  scope
) {
  params <- message[["params"]]
  modern <- is_modern(
    message
  )
  if (
    !isTRUE(
      entry$tool$execution$taskSupport %in%
        c(
          "optional",
          "required"
        )
    )
  ) {
    return(
      rpc_error(
        -32601,
        paste0(
          "Tool `",
          params[["name"]],
          "` does not run as a task."
        )
      )
    )
  }
  purge_tasks(
    store
  )
  working <- vapply(
    store$tasks,
    function(task) {
      refresh_task(
        task
      )
      task$status == "working"
    },
    logical(1)
  )
  if (sum(working) >= store$running) {
    return(
      rpc_error(
        -32603,
        "Too many tasks running: retry later."
      )
    )
  }
  now <- Sys.time()
  id <- nanonext::random(
    16
  )
  if (!is.null(call)) {
    call$task <- id
  }
  task <- list2env(
    list(
      id = id,
      scope = scope,
      modern = modern,
      client = client_capabilities(
        message
      ),
      text = text,
      call = call,
      round = 0,
      status = "working",
      created = now,
      updated = now,
      ttl = task_ttl(
        if (!modern && is.list(params[["task"]])) params[["task"]][["ttl"]],
        store$max_ttl
      ),
      handle = store$start(
        text,
        call
      )
    )
  )
  store$tasks[[task$id]] <- task
  created <- list(
    result = if (modern) {
      c(
        list(
          resultType = "task"
        ),
        task_view(
          task
        )
      )
    } else {
      list(
        task = task_view(
          task
        )
      )
    }
  )
  watch_task(
    store,
    task
  )
  created
}

watch_task <- function(
  store,
  task
) {
  store$wait(
    task_run(
      task
    ),
    function() {
      refresh_task(
        task
      )
      notify_session(
        task$call$session,
        list(
          jsonrpc = "2.0",
          method = "notifications/tasks/status",
          params = task_view(
            task
          )
        )
      )
      tell_listeners(
        task
      )
    }
  )
}

tell_listeners <- function(
  task
) {
  for (listener in task$listeners) {
    listener$notify(
      list(
        jsonrpc = "2.0",
        method = "notifications/tasks",
        params = detailed_task(
          task
        )
      )
    )
  }
}

task_list <- function(
  store,
  scope,
  params
) {
  if (is.null(scope)) {
    return(
      rpc_error(
        -32603,
        "The server lists the tasks of a session, and this request has none."
      )
    )
  }
  tasks <- Filter(
    function(task) {
      identical(
        task$scope,
        scope
      )
    },
    store$tasks
  )
  cursor <- if (is.list(params)) params[["cursor"]]
  after <- if (is.null(cursor)) {
    0
  } else if (is_string(cursor)) {
    match(
      cursor,
      names(
        tasks
      )
    )
  } else {
    NA
  }
  if (is.na(after)) {
    return(
      rpc_error(
        -32602,
        "Invalid cursor"
      )
    )
  }
  rest <- tasks[seq_along(tasks) > after]
  page <- utils::head(
    rest,
    100
  )
  list(
    result = Filter(
      Negate(
        is.null
      ),
      list(
        tasks = unname(
          lapply(
            page,
            function(task) {
              refresh_task(
                task
              )
              task_view(
                task
              )
            }
          )
        ),
        nextCursor = if (length(rest) > 100) page[[100]]$id
      )
    )
  )
}

task_ttl <- function(
  requested,
  max_ttl
) {
  if (is.numeric(requested) && length(requested) == 1 && requested > 0) {
    return(
      min(
        requested,
        max_ttl
      )
    )
  }
  max_ttl
}

task_view <- function(
  task
) {
  Filter(
    Negate(
      is.null
    ),
    list(
      taskId = task$id,
      status = task$status,
      statusMessage = task$message,
      createdAt = iso_time(
        task$created
      ),
      lastUpdatedAt = iso_time(
        task$updated
      ),
      ttl = if (!task$modern) task$ttl,
      ttlMs = if (task$modern) task$ttl,
      pollInterval = if (!task$modern) 1000,
      pollIntervalMs = if (task$modern) 1000
    )
  )
}

detailed_task <- function(
  task
) {
  c(
    task_view(
      task
    ),
    switch(
      task$status,
      completed = task$outcome["result"],
      failed = task$outcome["error"],
      input_required = list(
        inputRequests = task$requests
      )
    )
  )
}

refresh_task <- function(
  task
) {
  if (
    task$status == "working" &&
      !mirai::unresolved(task$handle) &&
      is.null(task$call$running)
  ) {
    settle_task(
      task,
      task$handle$data
    )
  }
}

task_run <- function(
  task
) {
  if (is.null(task$call$running)) {
    return(
      task$handle
    )
  }
  task$call$running
}

settle_task <- function(
  task,
  value
) {
  task$updated <- Sys.time()
  if (mirai::is_error_value(value)) {
    task$status <- "failed"
    task$message <- paste0(
      "The worker running the tool stopped: ",
      trimws(
        as.character(
          value
        )
      )
    )
    task$outcome <- rpc_error(
      -32603,
      task$message
    )
    return(
      invisible()
    )
  }
  if (task$modern && isTRUE(value$error$code == -32042)) {
    return(
      ask_page(
        task,
        value$error$data$elicitations[[1]]
      )
    )
  }
  if (identical(value$result$resultType, "input_required")) {
    if (task$modern) {
      return(
        ask_in_task(
          task,
          value$result$inputRequests
        )
      )
    }
    value$result <- error_result(
      "A task of a 2025-11-25 client cannot ask the client with ask()."
    )
  }
  task$outcome <- Filter(
    Negate(
      is.null
    ),
    value[c(
      "result",
      "error"
    )]
  )
  failed <- !is.null(value$error) ||
    (!task$modern && isTRUE(value$result$isError))
  task$status <- if (failed) "failed" else "completed"
  task$message <- if (!is.null(value$error)) {
    value$error$message
  } else if (failed) {
    value$result$content[[1]]$text
  }
}

ask_page <- function(
  task,
  elicitation
) {
  if (
    !url_supported(
      task$client
    )
  ) {
    return(
      fail_task(
        task,
        missing_url()
      )
    )
  }
  task$round <- task$round + 1
  task$status <- "input_required"
  task$requests <- input_requests(
    paste0(
      elicitation$elicitationId,
      "-",
      task$round
    ),
    elicitation[c(
      "mode",
      "message",
      "url"
    )]
  )
}

ask_in_task <- function(
  task,
  requests
) {
  for (request in requests) {
    if (
      !input_supported(
        request,
        task$client
      )
    ) {
      needs <- input_needs(
        request$method
      )
      return(
        fail_task(
          task,
          missing_capability(
            needs$need,
            needs$required
          )
        )
      )
    }
  }
  task$status <- "input_required"
  task$requests <- requests
}

fail_task <- function(
  task,
  outcome
) {
  task$status <- "failed"
  task$outcome <- outcome
  task$message <- outcome$error$message
  invisible()
}

answer_task <- function(
  store,
  task,
  responses
) {
  answered <- if (task$status == "input_required") {
    intersect(
      names(task$requests),
      names(responses)
    )
  }
  if (length(answered) == 0) {
    return(
      invisible()
    )
  }
  task$updated <- Sys.time()
  declined <- Filter(
    function(key) {
      identical(task$requests[[key]]$params$mode, "url") &&
        !identical(responses[[key]]$action, "accept")
    },
    answered
  )
  if (length(declined) > 0) {
    task$requests <- NULL
    task$status <- "completed"
    task$outcome <- list(
      result = error_result(
        page_declined
      )
    )
  } else {
    task$call$answers[answered] <- responses[answered]
    task$requests[answered] <- NULL
    if (length(task$requests) == 0) {
      task$requests <- NULL
      task$status <- "working"
      task$handle <- store$start(
        task$text,
        task$call
      )
      watch_task(
        store,
        task
      )
    }
  }
  tell_listeners(
    task
  )
}

task_result <- function(
  task,
  store
) {
  if (task$status == "working") {
    return(
      store$wait(
        task_run(
          task
        ),
        function() {
          refresh_task(
            task
          )
          task_payload(
            task
          )
        }
      )
    )
  }
  task_payload(
    task
  )
}

task_payload <- function(
  task
) {
  if (task$status == "cancelled") {
    return(
      rpc_error(
        -32603,
        "The task was cancelled."
      )
    )
  }
  if (!is.null(task$outcome$error)) {
    return(
      task$outcome
    )
  }
  result <- task$outcome$result
  result[["_meta"]] <- c(
    result[["_meta"]],
    list(
      "io.modelcontextprotocol/related-task" = list(
        taskId = task$id
      )
    )
  )
  list(
    result = result
  )
}

cancel_task <- function(
  task
) {
  if (task$status != "working") {
    return(
      rpc_error(
        -32602,
        paste0(
          "Cannot cancel task: already in terminal status '",
          task$status,
          "'"
        )
      )
    )
  }
  stop_task(
    task
  )
  list(
    result = task_view(
      task
    )
  )
}

stop_task <- function(
  task
) {
  mirai::stop_mirai(
    task$handle
  )
  task$status <- "cancelled"
  task$updated <- Sys.time()
  tell_listeners(
    task
  )
}

purge_tasks <- function(
  store
) {
  now <- Sys.time()
  expired <- vapply(
    store$tasks,
    function(task) {
      as.numeric(
        difftime(
          now,
          task$created,
          units = "secs"
        )
      ) *
        1000 >
        task$ttl
    },
    logical(1)
  )
  for (task in store$tasks[expired]) {
    refresh_task(
      task
    )
    if (task$status == "working") {
      mirai::stop_mirai(
        task$handle
      )
    }
  }
  store$tasks <- store$tasks[!expired]
}

wait_promise <- function(
  handle,
  then
) {
  promises::then(
    promises::as.promise(
      handle
    ),
    onFulfilled = function(value) {
      then()
    },
    onRejected = function(error) {
      then()
    }
  )
}

iso_time <- function(
  time
) {
  format(
    time,
    "%Y-%m-%dT%H:%M:%SZ",
    tz = "UTC"
  )
}
