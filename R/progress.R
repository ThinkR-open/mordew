#' Report the progress of a call
#'
#' Sends a progress notification to the MCP client while a tool, a resource,
#' a prompt or a completion function runs, when the client asked for the
#' progress of that call. Outside a server, or when the client did not ask,
#' it only checks its arguments, so the function stays callable anywhere.
#' The server sends at most ten notifications per second for a call and
#' drops the others, but for the last, which it sends before the answer,
#' and stops once the call has answered.
#'
#' @param progress Progress so far: a number, greater at each call.
#' @param total Total that `progress` reaches at the end, or `NULL` when it
#'   is not known.
#' @param message A sentence for the user about what is happening, or
#'   `NULL`.
#'
#' @return `NULL`, invisibly.
#' @examples
#' # Outside a server, it only checks its arguments.
#' report_progress(
#'   1,
#'   total = 3,
#'   message = "Reading the runs of 2025."
#' )
#' @export
report_progress <- function(
  progress,
  total = NULL,
  message = NULL
) {
  check_progress(
    progress,
    total,
    message
  )
  call <- the$call
  if (is.null(call) || !call$progress) {
    return(
      invisible()
    )
  }
  if (!is.null(call$last) && progress <= call$last) {
    stop(
      "Progress must increase: ",
      progress,
      " comes after ",
      call$last,
      ".",
      call. = FALSE
    )
  }
  call$last <- progress
  params <- Filter(
    Negate(
      is.null
    ),
    list(
      progress = progress,
      total = total,
      message = message
    )
  )
  now <- as.numeric(
    Sys.time()
  )
  if (now - call$sent < 0.1) {
    call$pending <- params
    return(
      invisible()
    )
  }
  call$sent <- now
  call$pending <- NULL
  send_front(
    call,
    "notifications/progress",
    params
  )
  invisible()
}

check_progress <- function(
  progress,
  total,
  message
) {
  if (!is_finite_number(progress)) {
    stop(
      "`progress` must be a finite number.",
      call. = FALSE
    )
  }
  if (!is.null(total) && !is_finite_number(total)) {
    stop(
      "`total` must be a finite number or NULL.",
      call. = FALSE
    )
  }
  if (
    !is.null(message) &&
      !(is.character(message) && length(message) == 1 && !is.na(message))
  ) {
    stop(
      "`message` must be a string or NULL.",
      call. = FALSE
    )
  }
}

is_finite_number <- function(
  x
) {
  is.numeric(x) && length(x) == 1 && is.finite(x)
}

new_context <- function(
  channel,
  package
) {
  list2env(
    c(
      channel,
      list(
        package = package,
        last = NULL,
        sent = 0,
        logged = numeric()
      )
    )
  )
}
