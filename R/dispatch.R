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

ask_inputs <- function(
  front,
  call,
  message,
  text,
  requests
) {
  for (request in requests) {
    if (
      !input_supported(
        request,
        call$client
      )
    ) {
      return(
        failure_response(
          message,
          paste0(
            "The call needs ",
            input_needs(
              request$method
            )$need,
            ", which the client did not declare."
          )
        )
      )
    }
  }
  ids <- paste0(
    "mordew-",
    vapply(
      requests,
      function(request) {
        nanonext::random(
          8
        )
      },
      ""
    )
  )
  answered <- Map(
    function(id, request) {
      answer <- promises::promise(
        function(resolve, reject) {
          front$elicitations[[id]] <- list(
            scope = call$scope,
            resolve = resolve
          )
        }
      )
      call$send(
        list(
          jsonrpc = "2.0",
          id = id,
          method = request$method,
          params = request$params
        )
      )
      answer
    },
    ids,
    requests
  )
  call$open()
  call$cancel <- function() {
    call$close()
    for (id in ids) {
      pending <- front$elicitations[[id]]
      front$elicitations[[id]] <- NULL
      call$send(
        list(
          jsonrpc = "2.0",
          method = "notifications/cancelled",
          params = list(
            requestId = id,
            reason = "The call was cancelled."
          )
        )
      )
      pending$resolve(
        NULL
      )
    }
  }
  promises::then(
    promises::promise_all(
      .list = unname(
        answered
      )
    ),
    function(answers) {
      call$close()
      if (call$cancelled) {
        return()
      }
      names(answers) <- names(requests)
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
        text,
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
