#' Expect a tool to answer extreme arguments
#'
#' Calls the tool through its MCP server with `args`, then replacing one
#' argument at a time by each extreme value its schema accepts: an empty or
#' a huge string, the bounds or the largest numbers. A boolean, an
#' enumeration, an array or an object has no extreme value yet: a tool
#' that takes only those is called once, with `args`. Expects an answer, success or
#' `isError`, to every call: not a server that hangs, nor a tool that runs
#' past the timeout of the server or stops the worker running it. The
#' server has no rate limit, so that every call runs the tool. A success can
#' still leak data, which this does not check.
#'
#' @inheritParams call_tool
#' @param args Named list of valid arguments, the base of every call. Invalid
#'   ones fail the expectation: the server would reject every call before the
#'   tool runs.
#' @param timeout Seconds to wait for each answer of the server.
#'
#' @return The expectation, invisibly.
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' expect_hostile_safe(
#'   "longest_runs",
#'   list(
#'     n = 3
#'   )
#' )
#' }
#' @export
expect_hostile_safe <- function(
  tool,
  args = list(),
  package = testthat::testing_package(),
  timeout = 90
) {
  tool_definition(
    tool,
    package
  )
  client <- start_server(
    package,
    options = "tool_calls = Inf"
  )
  on.exit(
    client_stop(
      client
    )
  )
  client$timeout <- timeout
  schema <- Find(
    function(listed) {
      identical(
        listed$name,
        tool
      )
    },
    client_request(
      client,
      "tools/list"
    )$result$tools
  )$inputSchema
  problem <- validate_arguments(
    args,
    schema
  )
  failure <- if (is.null(problem)) {
    hostile_failure(
      client,
      tool,
      args,
      schema$properties
    )
  } else {
    paste0(
      "The arguments of `",
      tool,
      "` are not valid: ",
      problem
    )
  }
  testthat::expect(
    is.null(
      failure
    ),
    as.character(
      failure
    )
  )
}

hostile_failure <- function(
  client,
  tool,
  args,
  properties
) {
  error <- call_failure(
    client,
    tool,
    args
  )
  if (!is.null(error)) {
    return(
      paste0(
        "Tool `",
        tool,
        "` failed with its arguments as given:\n",
        error
      )
    )
  }
  for (name in names(properties)) {
    for (value in extreme_values(properties[[name]])) {
      call <- args
      call[[name]] <- value
      error <- call_failure(
        client,
        tool,
        call
      )
      if (!is.null(error)) {
        return(
          paste0(
            "Tool `",
            tool,
            "` failed with `",
            name,
            "` = ",
            describe_value(
              value
            ),
            ":\n",
            error
          )
        )
      }
    }
  }
}

call_failure <- function(
  client,
  tool,
  args
) {
  tryCatch(
    unsafe_answer(
      request_tool(
        client,
        tool,
        args
      )
    ),
    error = conditionMessage
  )
}

unsafe_answer <- function(
  result
) {
  text <- result$content[[1]]$text
  if (
    isTRUE(result$isError) &&
      any(
        startsWith(
          text,
          c(
            "The worker running the tool stopped",
            "The tool did not finish within"
          )
        )
      )
  ) {
    text
  }
}

describe_value <- function(
  value
) {
  if (is.character(value)) {
    return(
      paste(
        "a string of",
        nchar(
          value
        ),
        "characters"
      )
    )
  }
  format(
    value
  )
}
