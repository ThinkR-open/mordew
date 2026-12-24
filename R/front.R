package_front <- function(
  package,
  workers,
  timeout,
  queue,
  completions,
  tool_calls,
  tasks,
  task_requests,
  key = state_key(),
  replica = NULL
) {
  entries <- served(
    package
  )
  if (
    !is_script(package) &&
      length(c(entries$registry, entries$resources, entries$prompts)) == 0
  ) {
    message(
      "`",
      package,
      "` serves no tool, resource or prompt: run `devtools::document()` to write its registry."
    )
  }
  server <- server_identity(
    package
  )
  check_skill_uris(
    server,
    entries$resources
  )
  pool <- new_pool(
    package,
    workers,
    timeout,
    queue
  )
  front <- new_front(
    server,
    entries$registry,
    entries$resources,
    entries$prompts,
    pool,
    rate_limits(
      completions,
      tool_calls,
      task_requests
    ),
    new_task_store(
      function(message, call) {
        pool_task(
          pool,
          message,
          server,
          call
        )
      },
      wait_promise,
      tasks,
      replica
    ),
    key,
    replica
  )
  front$channel <- new_channel()
  channel_receive(
    front
  )
  front
}

check_skill_uris <- function(
  server,
  resources
) {
  shared <- intersect(
    names(
      resources
    ),
    skill_uris(
      server
    )
  )
  if (length(shared) > 0) {
    stop(
      "`",
      shared[[1]],
      "` is the URI of a resource and of a file of a skill.",
      call. = FALSE
    )
  }
}

front_respond <- function(
  text,
  front,
  peer = new_peer()
) {
  read <- read_message(
    text
  )
  if (is.null(read$message)) {
    return(
      read$refusal
    )
  }
  front_answer(
    read$message,
    front,
    peer
  )
}

read_message <- function(
  text
) {
  message <- tryCatch(
    jsonlite::parse_json(
      text
    ),
    error = identity
  )
  if (inherits(message, "error")) {
    return(
      list(
        refusal = rpc_response(
          NULL,
          rpc_error(
            -32700,
            "Parse error"
          )
        )
      )
    )
  }
  if (!is_rpc_message(message)) {
    return(
      list(
        refusal = invalid_request(
          if (is_object(message) && is_request_id(message[["id"]])) {
            message[["id"]]
          }
        )
      )
    )
  }
  params <- message[["params"]]
  if (length(params) > 0 && !is_object(params)) {
    return(
      list(
        refusal = if (!is.null(message[["id"]])) {
          rpc_response(
            message[["id"]],
            rpc_error(
              -32602,
              "Invalid params"
            )
          )
        }
      )
    )
  }
  list(
    message = message
  )
}

front_answer <- function(
  message,
  front,
  peer
) {
  tryCatch(
    if (
      is_modern(
        message
      )
    ) {
      modern_respond(
        message,
        front,
        peer
      )
    } else {
      dispatch(
        message,
        front,
        peer
      )
    },
    error = function(error) {
      internal_error(
        message,
        error
      )
    }
  )
}

is_rpc_message <- function(
  message
) {
  is_object(
    message
  ) &&
    identical(
      message[["jsonrpc"]],
      "2.0"
    ) &&
    (!"id" %in% names(message) ||
      is_request_id(
        message[["id"]]
      )) &&
    (is.character(message[["method"]]) ||
      is_answer(
        message
      ))
}

is_request_id <- function(
  id
) {
  is_string(
    id
  ) ||
    (is.numeric(id) && length(id) == 1 && abs(id) < 2^53 && id == trunc(id))
}

internal_error <- function(
  request,
  error
) {
  message(
    conditionMessage(
      error
    )
  )
  if (!is.null(request[["id"]])) {
    rpc_response(
      request[["id"]],
      rpc_error(
        -32603,
        "Internal error"
      )
    )
  }
}

channel_receive <- function(
  front
) {
  promises::then(
    nanonext::recv_aio(
      front$channel$socket,
      mode = "string",
      cv = front$channel$cv
    ),
    onFulfilled = function(text) {
      tryCatch(
        forward_message(
          front,
          text
        ),
        error = function(error) {
          message(
            conditionMessage(
              error
            )
          )
        }
      )
      channel_receive(
        front
      )
    },
    onRejected = function(error) {
      NULL
    }
  )
}

forward_message <- function(
  front,
  text
) {
  sent <- jsonlite::parse_json(
    text
  )
  call <- front$calls[[sent$key]]
  params <- sent$params
  if (
    is.null(call) ||
      below_level(
        params$level,
        call$session$level
      )
  ) {
    return()
  }
  if (identical(sent$method, "end")) {
    return(
      call$end()
    )
  }
  if (identical(sent$method, "notifications/progress")) {
    params <- c(
      list(
        progressToken = call$token
      ),
      params
    )
  }
  message <- list(
    jsonrpc = "2.0",
    method = sent$method,
    params = params
  )
  if (identical(sent$method, "notifications/resources/updated")) {
    for (session in c(front$sessions, front$listeners)) {
      if (params$uri %in% session$subscriptions) {
        session$notify(
          message
        )
      }
    }
    return()
  }
  if (is.null(call$task)) {
    return(
      call$send(
        message
      )
    )
  }
  message$params[["_meta"]] <- list(
    "io.modelcontextprotocol/related-task" = list(
      taskId = call$task
    )
  )
  notify_session(
    call$session,
    message
  )
}
