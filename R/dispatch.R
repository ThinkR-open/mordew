dispatch <- function(
  message,
  front,
  peer
) {
  if (identical(message[["method"]], "initialize")) {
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
  if (identical(message[["method"]], "notifications/cancelled")) {
    return(
      cancel_call(
        front,
        peer,
        message[["params"]]
      )
    )
  }
  if (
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
  if (!is_worker_call(message)) {
    return(
      answer_in_front(
        front,
        peer,
        message
      )
    )
  }
  start_call(
    front,
    peer,
    message
  )
}

start_call <- function(
  front,
  peer,
  message
) {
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
    call,
    question,
    message,
    then
  )
}

answer_in_front <- function(
  front,
  peer,
  message
) {
  task <- task_response(
    message,
    front$tasks,
    peer$scope
  )
  if (!is.null(task)) {
    return(
      task
    )
  }
  handle_message(
    message,
    front$server,
    list(
      registry = visible_tools(
        front$registry,
        peer$client
      ),
      resources = front$resources,
      prompts = front$prompts
    )
  )
}

hand_over <- function(
  front,
  message,
  call
) {
  task <- start_task(
    message,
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

ask_inputs <- function(
  front,
  call,
  message,
  requests
) {
  needs <- unmet_needs(
    requests,
    call$client
  )
  if (!is.null(needs)) {
    return(
      failure_response(
        message,
        paste0(
          "The call needs ",
          needs$need,
          ", which the client did not declare."
        )
      )
    )
  }
  promises::then(
    ask_client(
      front,
      call,
      requests
    ),
    function(answers) {
      if (is.null(answers)) {
        return()
      }
      for (key in names(answers)) {
        answer <- answers[[key]]
        if (!is.null(answer$error)) {
          return(
            failure_response(
              message,
              paste0(
                "The client could not answer the request ",
                key,
                ": ",
                answer$error$message
              )
            )
          )
        }
        call$answers[[key]] <- answer$result
      }
      hand_over(
        front,
        message,
        call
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
  call$id <- if (is.null(message[["params"]][["task"]])) {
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
  call$channel <- list(
    url = front$channel$url,
    key = call$key,
    progress = !is.null(call$token)
  )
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

cancel_call <- function(
  front,
  peer,
  params
) {
  id <- params[["requestId"]]
  call <- Find(
    function(call) {
      !is.null(id) &&
        !is.null(peer$scope) &&
        is.null(call$task) &&
        identical(call$scope, peer$scope) &&
        same_id(
          call$id,
          id
        )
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

same_id <- function(
  a,
  b
) {
  identical(a, b) ||
    (is.numeric(a) && is.numeric(b) && isTRUE(a == b))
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
