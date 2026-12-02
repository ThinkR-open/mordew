rate_limits <- function(
  completions,
  tool_calls,
  task_requests
) {
  tasks <- new_rate_limit(
    task_requests,
    "Too many task requests: retry later."
  )
  list(
    "completion/complete" = new_rate_limit(
      completions,
      "Too many completion requests: retry later."
    ),
    "tools/call" = new_rate_limit(
      tool_calls,
      "Too many tool calls: retry later."
    ),
    "tasks/get" = tasks,
    "tasks/result" = tasks,
    "tasks/cancel" = tasks,
    "tasks/update" = tasks
  )
}

new_rate_limit <- function(
  per_second,
  refusal
) {
  limit <- new.env(
    parent = emptyenv()
  )
  limit$per_second <- per_second
  limit$refusal <- refusal
  limit$times <- numeric()
  limit
}

limited_response <- function(
  message,
  limits,
  scope = NULL
) {
  if (!is.list(message) || !is.character(message[["method"]])) {
    return(
      NULL
    )
  }
  limit <- limits[[message[["method"]]]]
  if (is.null(limit)) {
    return(
      NULL
    )
  }
  now <- as.numeric(
    Sys.time()
  )
  session <- c(
    scope,
    ""
  )[[1]]
  limit$times <- limit$times[limit$times > now - 1]
  if (sum(names(limit$times) == session) >= limit$per_second) {
    return(
      failure_response(
        message,
        limit$refusal
      )
    )
  }
  limit$times <- c(
    limit$times,
    stats::setNames(
      now,
      session
    )
  )
  NULL
}
