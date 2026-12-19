#' Run eval cases
#'
#' Asks a model each question and checks its tool calls against the answers
#' of the case. By default, the model is asked through a Claude Code session
#' restricted to the package's MCP server, which needs the `claude` CLI,
#' logged in: each run of a case costs one request. When
#' `ANTHROPIC_API_KEY` is set, as in CI, the session runs with `--bare`: it
#' leaves out the developer's `CLAUDE.md`, memory, hooks and plugins, so that
#' the results do not depend on the machine.
#'
#' @param cases A list of [eval_case()].
#' @param runs Number of times to ask each case: the model does not always
#'   answer the same way.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#' @param client Function that asks a model the question, through Claude Code
#'   by default. It takes the question and `mordew_wd`, gives the model the tools
#'   of the package's server only, stops when the server is not connected, and
#'   returns the calls of the model: a list of lists with elements `tool`, the
#'   name of the tool, and `args`, the named list of its arguments.
#'
#' @return A data frame with one row per run of a case: `question`, `run`,
#'   `passed`, the tool `calls` of the model, their number `n_calls`, and
#'   `too_many_calls`, `TRUE` when the model made more calls than the longest
#'   answer of the case. It prints one line per question, with its score. The
#'   questions with a failed run or too many calls come last, with the calls
#'   of the model. `as.data.frame()` gives the full table.
#'
#' @examples
#' \dontrun{
#' # In the folder of a package made by create_mordew(), with Claude Code:
#' results <- run_evals(
#'   list(
#'     eval_case(
#'       "Show me my long runs in 2024.",
#'       tool_call(
#'         "get_runs",
#'         year = 2024,
#'         type = "long"
#'       )
#'     )
#'   ),
#'   runs = 5
#' )
#' assert_pass_rate(
#'   results
#' )
#' }
#' @export
run_evals <- function(
  cases,
  runs = 1,
  mordew_wd = get_mordew_wd(),
  client = claude_tool_calls
) {
  if (!is.null(cases$question)) {
    stop(
      "`cases` is a list of `eval_case()`.",
      call. = FALSE
    )
  }
  do.call(
    rbind,
    Map(
      eval_run,
      rep(
        cases,
        each = runs
      ),
      seq_len(
        runs
      ),
      MoreArgs = list(
        mordew_wd = mordew_wd,
        client = client
      )
    )
  )
}

eval_run <- function(
  case,
  run,
  mordew_wd,
  client
) {
  calls <- client(
    case$question,
    mordew_wd
  )
  result <- data.frame(
    question = case$question,
    run = run,
    passed = case_passes(
      case$answers,
      calls
    ),
    calls = describe_calls(
      calls
    ),
    n_calls = length(
      calls
    ),
    too_many_calls = length(
      calls
    ) >
      max(
        lengths(
          case$answers
        ),
        0
      )
  )
  class(result) <- c(
    "mordew_evals",
    "data.frame"
  )
  result
}

describe_calls <- function(
  calls
) {
  paste(
    vapply(
      calls,
      function(call) {
        paste(
          call$tool,
          jsonlite::toJSON(
            call$args,
            auto_unbox = TRUE
          )
        )
      },
      character(
        1
      )
    ),
    collapse = " + "
  )
}

#' @export
print.mordew_evals <- function(
  x,
  ...
) {
  columns <- c(
    "question",
    "passed",
    "calls",
    "too_many_calls"
  )
  if (!all(columns %in% names(x))) {
    return(
      NextMethod()
    )
  }
  question <- factor(
    x$question,
    unique(
      x$question
    )
  )
  failures_last <- order(
    tapply(
      !x$passed,
      question,
      any
    ),
    tapply(
      x$too_many_calls,
      question,
      any
    )
  )
  writeLines(
    c(
      unlist(
        lapply(
          split(
            x,
            question
          )[failures_last],
          question_lines
        )
      ),
      "",
      paste(
        score(
          x$passed
        ),
        "passed"
      )
    )
  )
  invisible(
    x
  )
}

question_lines <- function(
  runs
) {
  passed <- all(
    runs$passed
  )
  c(
    paste0(
      if (passed) "\u2714 " else "\u2716 ",
      score(
        runs$passed
      ),
      "  ",
      runs$question[1]
    ),
    if (!passed || any(runs$too_many_calls)) {
      count_calls(
        runs$calls
      )
    }
  )
}

count_calls <- function(
  calls
) {
  calls[calls == ""] <- "no call"
  counts <- sort(
    table(
      calls
    ),
    decreasing = TRUE
  )
  paste0(
    "       ",
    counts,
    "\u00d7 ",
    names(
      counts
    )
  )
}

score <- function(
  passed
) {
  paste0(
    sum(
      passed
    ),
    "/",
    length(
      passed
    )
  )
}
