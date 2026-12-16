respond <- function(
  text,
  server,
  registry,
  envir,
  resources,
  prompts,
  limits = NULL,
  tasks = NULL,
  elicited = NULL,
  scope = NULL
) {
  message <- tryCatch(
    jsonlite::parse_json(
      text
    ),
    error = identity
  )
  if (
    inherits(
      message,
      "error"
    )
  ) {
    return(
      rpc_response(
        NULL,
        rpc_error(
          -32700,
          "Parse error"
        )
      )
    )
  }
  limited <- limited_response(
    message,
    limits,
    scope
  )
  if (!is.null(limited)) {
    return(
      limited
    )
  }
  task <- task_response(
    message,
    text,
    registry,
    tasks,
    scope = scope
  )
  if (!is.null(task)) {
    return(
      task
    )
  }
  stdout_to_stderr(
    handle_message(
      message,
      server,
      registry,
      envir,
      resources,
      prompts,
      elicited
    )
  )
}

stdout_to_stderr <- function(
  code
) {
  sink(
    stderr()
  )
  on.exit(
    sink()
  )
  code
}
