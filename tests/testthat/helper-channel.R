local_worker_call <- function(
  progress = TRUE,
  env = parent.frame()
) {
  url <- paste0(
    "inproc://mordew-channel-",
    nanonext::random(
      4
    )
  )
  socket <- nanonext::socket(
    "pull",
    listen = url
  )
  withr::defer(
    close(
      socket
    ),
    envir = env
  )
  the$call <- new_context(
    list(
      url = url,
      key = "k1",
      progress = progress
    ),
    "runlog"
  )
  withr::defer(
    the$call <- NULL,
    envir = env
  )
  socket
}

received <- function(
  socket
) {
  text <- nanonext::recv(
    socket,
    mode = "string",
    block = 500
  )
  if (!nanonext::is_error_value(text)) {
    text
  }
}
