new_front <- function(
  server = NULL,
  registry = list(),
  envir = NULL,
  resources = list(),
  prompts = list(),
  pool = NULL,
  limits = NULL,
  tasks = NULL
) {
  list2env(
    list(
      server = server,
      registry = registry,
      envir = envir,
      resources = resources,
      prompts = prompts,
      pool = pool,
      limits = limits,
      tasks = tasks,
      sessions = list(),
      listeners = list(),
      calls = list(),
      elicitations = list(),
      channel = NULL,
      state_key = state_key()
    )
  )
}

state_key <- function() {
  key <- Sys.getenv(
    "MORDEW_STATE_KEY"
  )
  if (nzchar(key)) {
    key
  } else {
    nanonext::random(
      32
    )
  }
}

new_peer <- function(
  scope = NULL,
  client = NULL,
  send = ignore_message,
  session = new.env(),
  on_close = ignore_message
) {
  list2env(
    list(
      scope = scope,
      client = client,
      send = send,
      session = session,
      on_close = on_close,
      initialized = FALSE
    )
  )
}

ignore_message <- function(
  message
) {
  NULL
}

notify_session <- function(
  session,
  message
) {
  if (!is.null(session$notify)) {
    session$notify(
      message
    )
  }
}

package_front <- function(
  package,
  workers,
  timeout,
  queue,
  completions,
  tool_calls,
  tasks,
  task_requests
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
  pool <- new_pool(
    package,
    workers,
    timeout,
    queue
  )
  front <- new_front(
    server,
    entries$registry,
    entries$envir,
    entries$resources,
    entries$prompts,
    pool,
    rate_limits(
      completions,
      tool_calls,
      task_requests
    ),
    new_task_store(
      function(text, call) {
        pool_task(
          pool,
          text,
          server,
          call
        )
      },
      wait_promise,
      tasks
    )
  )
  front$channel <- new_channel()
  channel_receive(
    front
  )
  front
}

front_respond <- function(
  text,
  front,
  peer = new_peer()
) {
  message <- json_message(
    text
  )
  if (
    is_object(message) &&
      !is_rpc_message(
        message
      )
  ) {
    return(
      invalid_request(
        if (is_request_id(message[["id"]])) message[["id"]]
      )
    )
  }
  tryCatch(
    if (
      is_modern(
        message
      )
    ) {
      modern_respond(
        message,
        text,
        front,
        peer
      )
    } else {
      dispatch(
        message,
        text,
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
    (is.numeric(id) && length(id) == 1 && id %% 1 == 0)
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
  if (is.list(request) && !is.null(request[["id"]])) {
    rpc_response(
      request[["id"]],
      rpc_error(
        -32603,
        "Internal error"
      )
    )
  }
}

dispatch <- function(
  message,
  text,
  front,
  peer
) {
  if (
    is.list(message) &&
      identical(message[["method"]], "initialize") &&
      is.list(message[["params"]])
  ) {
    capabilities <- message[["params"]][["capabilities"]]
    peer$client <- if (is.list(capabilities)) capabilities
    peer$initialized <- TRUE
  }
  if (is_answer(message)) {
    return(
      answer_elicitation(
        front,
        peer,
        message
      )
    )
  }
  if (
    is.list(message) &&
      identical(message[["method"]], "notifications/cancelled")
  ) {
    return(
      cancel_call(
        front,
        peer,
        message[["params"]]
      )
    )
  }
  if (
    is.list(message) &&
      identical(message[["method"]], "logging/setLevel") &&
      !is.null(message[["id"]])
  ) {
    return(
      set_level(
        peer,
        message
      )
    )
  }
  if (
    is.list(message) &&
      !is.null(message[["id"]]) &&
      isTRUE(
        message[["method"]] %in%
          c(
            "resources/subscribe",
            "resources/unsubscribe"
          )
      )
  ) {
    return(
      subscribe(
        front,
        peer,
        message
      )
    )
  }
  if (
    is.null(front$pool) ||
      !is_worker_call(
        message
      )
  ) {
    return(
      respond(
        text,
        front$server,
        visible_tools(
          front$registry,
          peer$client
        ),
        front$envir,
        front$resources,
        front$prompts,
        front$limits,
        front$tasks,
        scope = peer$scope
      )
    )
  }
  limited <- limited_response(
    message,
    front$limits,
    peer$scope
  )
  if (!is.null(limited)) {
    return(
      limited
    )
  }
  call <- new_call(
    front,
    message,
    peer
  )
  question <- elicitation_question(
    front,
    message
  )
  then <- function() {
    hand_over(
      front,
      message,
      text,
      call
    )
  }
  if (is.null(question)) {
    return(
      then()
    )
  }
  if (
    is_modern(
      message
    )
  ) {
    return(
      ask_in_result(
        call,
        question,
        message,
        then
      )
    )
  }
  ask_user(
    front,
    peer,
    call,
    question,
    message,
    then
  )
}

hand_over <- function(
  front,
  message,
  text,
  call
) {
  task <- task_response(
    message,
    text,
    front$registry,
    front$tasks,
    call
  )
  if (!is.null(task)) {
    return(
      task
    )
  }
  response <- pool_call(
    front$pool,
    message,
    text,
    front$server,
    call
  )
  if (!promises::is.promise(response)) {
    return(
      response
    )
  }
  promises::then(
    response,
    function(response) {
      if (
        is_modern(
          message
        )
      ) {
        return(
          response
        )
      }
      if (identical(response$result$resultType, "input_required")) {
        return(
          ask_inputs(
            front,
            call,
            message,
            text,
            response$result$inputRequests
          )
        )
      }
      keep_elicitations(
        url_fallback(
          response,
          call,
          message
        ),
        call$session
      )
    }
  )
}

url_fallback <- function(
  response,
  call,
  message
) {
  if (
    !isTRUE(response$error$code == -32042) ||
      url_supported(
        call$client
      )
  ) {
    return(
      response
    )
  }
  failure_response(
    message,
    "This request needs the user to open a web page, and the client cannot open one."
  )
}

new_call <- function(
  front,
  message,
  peer
) {
  call <- new.env()
  call$key <- nanonext::random(
    8
  )
  call$scope <- peer$scope
  call$id <- if (
    !is.list(message[["params"]]) || is.null(message[["params"]][["task"]])
  ) {
    message[["id"]]
  }
  call$cancelled <- FALSE
  call$token <- progress_token(
    message
  )
  call$send <- peer$send
  call$client <- peer$client
  call$answers <- peer$answers
  call$session <- peer$session
  call$channel <- if (!is.null(front$channel)) {
    list(
      url = front$channel$url,
      key = call$key,
      progress = !is.null(call$token)
    )
  }
  call$open <- function() {
    front$calls[[call$key]] <- call
  }
  call$close <- function() {
    front$calls[[call$key]] <- NULL
  }
  call$end <- function() {
    NULL
  }
  stop_on_close(
    front,
    peer,
    call$key
  )
  call
}

stop_on_close <- function(
  front,
  peer,
  key
) {
  peer$on_close(
    function() {
      call <- front$calls[[key]]
      if (!is.null(call) && is.null(call$task)) {
        stop_request(
          call,
          "the client closed its stream"
        )
      }
    }
  )
}

stop_request <- function(
  call,
  reason
) {
  message(
    log_line(
      paste0(
        "Request ",
        call$id,
        " cancelled",
        if (is.character(reason)) paste0(": ", reason) else "."
      )
    )
  )
  call$cancelled <- TRUE
  call$cancel()
}

log_line <- function(
  text
) {
  gsub(
    "[\r\n]+",
    " ",
    sanitize_text(
      text
    )
  )
}

cancel_call <- function(
  front,
  peer,
  params
) {
  id <- if (is.list(params)) params[["requestId"]]
  call <- Find(
    function(call) {
      !is.null(id) &&
        !is.null(peer$scope) &&
        is.null(call$task) &&
        identical(call$scope, peer$scope) &&
        identical(call$id, id)
    },
    front$calls
  )
  if (!is.null(call)) {
    stop_request(
      call,
      params[["reason"]]
    )
  }
  NULL
}

progress_token <- function(
  message
) {
  token <- meta_field(
    message,
    "progressToken"
  )
  if (
    length(token) == 1 &&
      (is.character(token) || (is.numeric(token) && token == round(token)))
  ) {
    token
  }
}

json_message <- function(
  text
) {
  tryCatch(
    jsonlite::parse_json(
      text
    ),
    error = function(error) {
      NULL
    }
  )
}
