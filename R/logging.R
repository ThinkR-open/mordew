#' Send a log message to the client
#'
#' Sends a log message to the MCP client while a tool, a resource, a prompt
#' or a completion function runs. The client gets the messages at the level
#' it set and above, `info` and above until it sets one. Outside a server,
#' it only checks its arguments, so the function stays callable anywhere.
#' The server sends at most ten messages per second for a call and drops the
#' others, and stops once the call has answered. A message must hold no
#' secret, no personal data and no internal detail that would help an
#' attack: the server only removes control characters from its text.
#'
#' @param data What to log: a string, a number, a logical, or a list, which
#'   the client gets as JSON. A list that JSON cannot write, such as one
#'   that holds an environment, is dropped, and the call goes on.
#' @param level The severity, from the least to the most severe: `"debug"`,
#'   `"info"`, `"notice"`, `"warning"`, `"error"`, `"critical"`, `"alert"`
#'   or `"emergency"`.
#' @param logger The name of the logger, or `NULL` for the name of the
#'   package.
#'
#' @return `NULL`, invisibly.
#' @examples
#' # Outside a server, it only checks its arguments.
#' log_message(
#'   "Reading the runs of 2025.",
#'   level = "debug"
#' )
#' @export
log_message <- function(
  data,
  level = "info",
  logger = NULL
) {
  check_log(
    data,
    level,
    logger
  )
  call <- the$call
  if (is.null(call)) {
    return(
      invisible()
    )
  }
  now <- as.numeric(
    Sys.time()
  )
  call$logged <- call$logged[now - call$logged < 1]
  if (length(call$logged) >= 10) {
    return(
      invisible()
    )
  }
  call$logged <- c(
    call$logged,
    now
  )
  tryCatch(
    send_front(
      call,
      "notifications/message",
      list(
        level = level,
        logger = if (is.null(logger)) call$package else logger,
        data = rapply(
          list(
            data
          ),
          sanitize_text,
          classes = "character",
          how = "replace"
        )[[1]]
      )
    ),
    error = function(error) {
      NULL
    }
  )
  invisible()
}

log_levels <- c(
  "debug",
  "info",
  "notice",
  "warning",
  "error",
  "critical",
  "alert",
  "emergency"
)

is_level <- function(
  level
) {
  is_string(level) && level %in% log_levels
}

check_log <- function(
  data,
  level,
  logger
) {
  if (!is_level(level)) {
    stop(
      "`level` must be one of ",
      paste(
        log_levels,
        collapse = ", "
      ),
      ".",
      call. = FALSE
    )
  }
  if (!is.null(logger) && !is_string(logger)) {
    stop(
      "`logger` must be a string or NULL.",
      call. = FALSE
    )
  }
  if (
    !(is.character(data) ||
      is.numeric(data) ||
      is.logical(data) ||
      is.list(data))
  ) {
    stop(
      "`data` must be text, a number, a logical or a list.",
      call. = FALSE
    )
  }
}

set_level <- function(
  peer,
  message
) {
  level <- message[["params"]][["level"]]
  rpc_response(
    message[["id"]],
    if (!is_level(level)) {
      invalid_level()
    } else if (is.null(peer$scope)) {
      rpc_error(
        -32603,
        "The server keeps the log level of a session, and this request has none."
      )
    } else {
      peer$session$level <- level
      list(
        result = empty_object()
      )
    }
  )
}

invalid_level <- function() {
  rpc_error(
    -32602,
    paste0(
      "The log level must be one of ",
      paste(
        log_levels,
        collapse = ", "
      ),
      "."
    )
  )
}

below_level <- function(
  level,
  threshold
) {
  !is.null(level) &&
    match(level, log_levels) <
      match(
        if (is.null(threshold)) "info" else threshold,
        c(
          log_levels,
          "off"
        )
      )
}
