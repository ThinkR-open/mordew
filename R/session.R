new_front <- function(
  server = NULL,
  registry = list(),
  resources = list(),
  prompts = list(),
  pool = NULL,
  limits = NULL,
  tasks = NULL,
  key = state_key(),
  replica = NULL
) {
  list2env(
    list(
      server = server,
      registry = registry,
      resources = resources,
      prompts = prompts,
      pool = pool,
      limits = limits,
      tasks = tasks,
      sessions = list(),
      listeners = list(),
      calls = list(),
      elicitations = list(),
      channel = NULL,
      state_key = key,
      replica = replica
    )
  )
}

new_peer <- function(
  scope = NULL,
  client = NULL,
  send = ignore_message,
  session = new.env(),
  on_close = ignore_message
) {
  list2env(
    list(
      scope = scope,
      client = client,
      send = send,
      session = session,
      on_close = on_close,
      initialized = FALSE
    )
  )
}

ignore_message <- function(
  message
) {
  NULL
}

notify_session <- function(
  session,
  message
) {
  if (!is.null(session$notify)) {
    session$notify(
      message
    )
  }
}

stop_on_close <- function(
  front,
  peer,
  key
) {
  peer$on_close(
    function() {
      call <- front$calls[[key]]
      if (!is.null(call) && is.null(call$task)) {
        stop_request(
          call,
          "the client closed its stream"
        )
      }
    }
  )
}

stop_request <- function(
  call,
  reason
) {
  message(
    log_line(
      paste0(
        "Request ",
        call$id,
        " cancelled",
        if (is.character(reason)) paste0(": ", reason) else "."
      )
    )
  )
  call$cancelled <- TRUE
  call$cancel()
}

close_listening <- function(
  session
) {
  stream <- session$listening
  if (!is.null(stream)) {
    stream$closed <- TRUE
    stream$conn$close()
    session$streams[[stream$id]] <- NULL
  }
}

log_line <- function(
  text
) {
  gsub(
    "[\r\n]+",
    " ",
    sanitize_text(
      text
    )
  )
}
