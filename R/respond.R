respond <- function(
  message,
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
