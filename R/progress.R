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
  now <- as.numeric(
    Sys.time()
  )
  if (now - call$sent < 0.1) {
    return(
      invisible()
    )
  }
  call$sent <- now
  send_front(
    call,
    "notifications/progress",
    Filter(
      Negate(
        is.null
      ),
      list(
        progress = progress,
        total = total,
        message = message
      )
    )
  )
  invisible()
}

send_front <- function(
  call,
  method,
  params,
  block = FALSE
) {
  nanonext::send(
    channel_socket(
      call$url
    ),
    as.character(
      json_line(
        list(
          key = call$key,
          method = method,
          params = params
        )
      )
    ),
    mode = "raw",
    block = block
  )
}

send_end <- function(
  call
) {
  if (!is.null(call)) {
    send_front(
      call,
      "end",
      NULL,
      block = 1000
    )
  }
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

channel_socket <- function(
  url
) {
  if (is.null(the$sockets[[url]])) {
    socket <- nanonext::socket(
      "push",
      dial = url
    )
    nanonext::opt(
      socket,
      "send-buffer"
    ) <- 32L
    the$sockets[[url]] <- socket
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
    ),
    cv = nanonext::cv()
  )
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
