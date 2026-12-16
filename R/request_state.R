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

request_answers <- function(
  front,
  message
) {
  params <- message[["params"]]
  answers <- as.list(
    params[["inputResponses"]]
  )
  state <- params[["requestState"]]
  if (is.null(state)) {
    return(
      list(
        answers = answers
      )
    )
  }
  opened <- open_state(
    front$state_key,
    state
  )
  if (
    !identical(opened$target, request_target(message)) ||
      opened$expires < as.numeric(Sys.time())
  ) {
    return(
      list(
        error = rpc_error(
          -32602,
          "The requestState of the request is not one the server gave for this call, or it has expired."
        )
      )
    )
  }
  previous <- as.list(
    opened$answers
  )
  previous[names(answers)] <- answers
  list(
    answers = previous
  )
}

seal_inputs <- function(
  response,
  front,
  message,
  answers,
  client
) {
  if (!identical(response$result$resultType, "input_required")) {
    return(
      response
    )
  }
  for (request in response$result$inputRequests) {
    if (
      !input_supported(
        request,
        client
      )
    ) {
      needs <- input_needs(
        request$method
      )
      return(
        rpc_response(
          message[["id"]],
          missing_capability(
            needs$need,
            needs$required
          )
        )
      )
    }
  }
  body <- base64(
    as.character(
      json_line(
        list(
          target = request_target(
            message
          ),
          answers = if (length(answers) > 0) answers else empty_object(),
          expires = as.numeric(
            Sys.time()
          ) +
            3600
        )
      )
    )
  )
  response$result$requestState <- paste0(
    body,
    ".",
    digest::hmac(
      front$state_key,
      body,
      "sha256"
    )
  )
  response
}

open_state <- function(
  key,
  state
) {
  parts <- if (is_string(state)) {
    strsplit(
      state,
      ".",
      fixed = TRUE
    )[[1]]
  }
  if (
    length(parts) == 2 &&
      same_secret(
        parts[[2]],
        digest::hmac(
          key,
          parts[[1]],
          "sha256"
        )
      )
  ) {
    json_message(
      rawToChar(
        jsonlite::base64_dec(
          parts[[1]]
        )
      )
    )
  }
}

request_target <- function(
  message
) {
  params <- message[["params"]]
  paste(
    message[["method"]],
    if (identical(message[["method"]], "resources/read")) {
      params[["uri"]]
    } else {
      params[["name"]]
    },
    digest::digest(
      sorted_by_name(
        params[["arguments"]]
      ),
      "sha256"
    )
  )
}

sorted_by_name <- function(
  x
) {
  if (!is.list(x)) {
    return(
      x
    )
  }
  if (!is.null(names(x))) {
    x <- x[order(
      names(x),
      method = "radix"
    )]
  }
  lapply(
    x,
    sorted_by_name
  )
}

same_secret <- function(
  given,
  token
) {
  given <- charToRaw(
    given
  )
  token <- charToRaw(
    token
  )
  length(
    given
  ) ==
    length(
      token
    ) &&
    all(
      xor(
        given,
        token
      ) ==
        as.raw(
          0
        )
    )
}
