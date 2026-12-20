the <- new.env(
  parent = emptyenv()
)

the$sockets <- list()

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
    if (!is.null(call$pending)) {
      send_front(
        call,
        "notifications/progress",
        call$pending
      )
    }
    send_front(
      call,
      "end",
      NULL,
      block = 1000
    )
  }
}
