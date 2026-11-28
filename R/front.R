new_front <- function(
  server = NULL,
  registry = list(),
  envir = NULL,
  resources = list(),
  prompts = list(),
  pool = NULL,
  limits = NULL,
  tasks = NULL
) {
  list2env(
    list(
      server = server,
      registry = registry,
      envir = envir,
      resources = resources,
      prompts = prompts,
      pool = pool,
      limits = limits,
      tasks = tasks
    )
  )
}

package_front <- function(
  package,
  workers,
  timeout,
  queue,
  completions,
  tool_calls,
  tasks,
  task_requests
) {
  namespace <- asNamespace(
    package
  )
  server <- server_identity(
    package
  )
  pool <- new_pool(
    package,
    workers,
    timeout,
    queue
  )
  new_front(
    server,
    namespace$mordew_registry,
    namespace,
    namespace$mordew_resources,
    namespace$mordew_prompts,
    pool,
    rate_limits(
      completions,
      tool_calls,
      task_requests
    ),
    new_task_store(
      function(text) {
        pool_task(
          pool,
          text,
          server
        )
      },
      wait_promise,
      tasks
    )
  )
}

front_respond <- function(
  text,
  front
) {
  message <- if (!is.null(front$pool)) {
    worker_message(
      text
    )
  }
  if (is.null(message)) {
    return(
      respond(
        text,
        front$server,
        front$registry,
        front$envir,
        front$resources,
        front$prompts,
        front$limits,
        front$tasks
      )
    )
  }
  limited <- limited_response(
    message,
    front$limits
  )
  if (!is.null(limited)) {
    return(
      limited
    )
  }
  task <- task_response(
    message,
    text,
    front$registry,
    front$tasks
  )
  if (!is.null(task)) {
    return(
      task
    )
  }
  pool_call(
    front$pool,
    message,
    text,
    front$server
  )
}
