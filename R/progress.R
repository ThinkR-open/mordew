the <- new.env(
  parent = emptyenv()
)
the$sockets <- list()

#' Report the progress of a call
#'
#' Sends a progress notification to the MCP client while a tool, a resource,
#' a prompt or a completion function runs, when the client asked for the
#' progress of that call. Outside a server, or when the client did not ask,
#' it only checks its arguments, so the function stays callable anywhere.
#' The server sends at most ten notifications per second for a call and
#' drops the others, and stops once the call has answered.
#'
#' @param progress Progress so far: a number, greater at each call.
#' @param total Total that `progress` reaches at the end, or `NULL` when it
#'   is not known.
#' @param message A sentence for the user about what is happening, or
#'   `NULL`.
#'
#' @return `NULL`, invisibly.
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
  call <- the$progress
  if (is.null(call)) {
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
  now <- as.numeric(
    Sys.time()
  )
  if (now - call$sent < 0.1) {
    return(
      invisible()
    )
  }
  call$sent <- now
  nanonext::send(
    progress_socket(
      call$url
    ),
    as.character(
      json_line(
        Filter(
          Negate(
            is.null
          ),
          list(
            key = call$key,
            progress = progress,
            total = total,
            message = message
          )
        )
      )
    ),
    mode = "raw",
    block = FALSE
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

new_progress <- function(
  progress
) {
  list2env(
    c(
      progress,
      list(
        last = NULL,
        sent = 0
      )
    )
  )
}

progress_socket <- function(
  url
) {
  if (is.null(the$sockets[[url]])) {
    the$sockets[[url]] <- nanonext::socket(
      "push",
      dial = url
    )
  }
  the$sockets[[url]]
}

new_channel <- function() {
  url <- mirai::local_url()
  list(
    url = url,
    socket = nanonext::socket(
      "pull",
      listen = url
    )
  )
}

channel_receive <- function(
  front
) {
  promises::then(
    nanonext::recv_aio(
      front$channel$socket,
      mode = "string"
    ),
    onFulfilled = function(text) {
      forward_progress(
        front,
        text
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

forward_progress <- function(
  front,
  text
) {
  progress <- jsonlite::fromJSON(
    text,
    simplifyVector = FALSE
  )
  call <- front$calls[[progress$key]]
  if (!is.null(call)) {
    call$send(
      list(
        jsonrpc = "2.0",
        method = "notifications/progress",
        params = c(
          list(
            progressToken = call$token
          ),
          progress[names(progress) != "key"]
        )
      )
    )
  }
}
