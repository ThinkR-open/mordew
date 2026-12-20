empty_object <- function() {
  structure(
    list(),
    names = character()
  )
}

as_object <- function(
  fields
) {
  object <- empty_object()
  object[names(fields)] <- fields
  object
}

rpc_response <- function(
  id,
  body
) {
  c(
    list(
      jsonrpc = "2.0",
      id = id
    ),
    body
  )
}

rpc_error <- function(
  code,
  message
) {
  list(
    error = list(
      code = code,
      message = message
    )
  )
}

invalid_request <- function(
  id
) {
  rpc_response(
    id,
    rpc_error(
      -32600,
      "Invalid Request"
    )
  )
}

failure_response <- function(
  message,
  text
) {
  rpc_response(
    message[["id"]],
    if (identical(message[["method"]], "tools/call")) {
      list(
        result = error_result(
          text
        )
      )
    } else {
      rpc_error(
        -32603,
        text
      )
    }
  )
}

list_result <- function(
  params,
  field,
  items
) {
  if (!is.null(params[["cursor"]])) {
    return(
      rpc_error(
        -32602,
        "Invalid cursor"
      )
    )
  }
  list(
    result = stats::setNames(
      list(
        items
      ),
      field
    )
  )
}

entry_of <- function(
  entries,
  key
) {
  if (is.character(key) && length(key) == 1) {
    entries[[key]]
  }
}

json_line <- function(
  message
) {
  if (
    is.list(message) &&
      is_whole_double(
        message[["id"]]
      )
  ) {
    message[["id"]] <- structure(
      sprintf(
        "%.0f",
        message[["id"]]
      ),
      class = "json"
    )
  }
  jsonlite::toJSON(
    message,
    auto_unbox = TRUE,
    digits = NA,
    null = "null",
    json_verbatim = TRUE
  )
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

is_whole_double <- function(
  x
) {
  is.double(x) && length(x) == 1 && is.finite(x) && x == trunc(x)
}

is_object <- function(
  x
) {
  is.list(x) && !is.null(names(x))
}

is_string <- function(
  x
) {
  is.character(x) && length(x) == 1 && !is.na(x)
}

utf8_text <- function(
  bytes
) {
  text <- rawToChar(
    bytes
  )
  Encoding(text) <- "UTF-8"
  text
}

is_named_call <- function(
  params
) {
  is.character(params[["name"]]) &&
    (length(params[["arguments"]]) == 0 ||
      !is.null(names(params[["arguments"]])))
}
