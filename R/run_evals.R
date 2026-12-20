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
#' @return A data frame with one row per run of a case: the number of the
#'   `case`, its `question`, `run`, `passed`, the answers `expected`, the tool
#'   `calls` of the model, their number `n_calls`, and `too_many_calls`,
#'   `TRUE` when the model made more calls than the longest answer of the
#'   case. A run whose client fails is a failed run, its `calls` the error,
#'   and the other runs go on. Printing it groups the
#'   identical runs of each case: how many they are, their result and the
#'   tools the model called, with the answers expected when a run failed. The
#'   questions with a failed run come last. `as.data.frame()` gives the full
#'   table.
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
      rep(
        seq_along(
          cases
        ),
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
  number,
  run,
  mordew_wd,
  client
) {
  calls <- tryCatch(
    client(
      case$question,
      mordew_wd
    ),
    error = identity
  )
  error <- if (inherits(calls, "error")) {
    conditionMessage(
      calls
    )
  }
  if (!is.null(error)) {
    calls <- list()
  }
  result <- data.frame(
    case = number,
    question = case$question,
    run = run,
    passed = is.null(error) &&
      case_passes(
        case$answers,
        calls
      ),
    expected = paste(
      vapply(
        case$answers,
        describe_calls,
        character(
          1
        )
      ),
      collapse = " or "
    ),
    calls = if (is.null(error)) {
      describe_calls(
        calls
      )
    } else {
      paste(
        "error:",
        error
      )
    },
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
          describe_args(
            call$args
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

describe_args <- function(
  args
) {
  args <- lapply(
    args,
    function(arg) {
      if (inherits(arg, "partial")) {
        arg <- structure(
          sprintf(
            'partial("%s")',
            arg
          ),
          class = "json"
        )
      }
      arg
    }
  )
  # With names, a call without arguments is written {}, as the model sends it
  names(args) <- as.character(
    names(
      args
    )
  )
  jsonlite::toJSON(
    args,
    auto_unbox = TRUE,
    json_verbatim = TRUE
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
    "expected",
    "calls",
    "too_many_calls"
  )
  if (!all(columns %in% names(x))) {
    return(
      NextMethod()
    )
  }
  results <- c(
    "passed",
    "passed with extra call(s)",
    "failed"
  )
  key <- case_key(
    x
  )
  runs <- data.frame(
    group = factor(
      key,
      unique(
        key
      )
    ),
    question = x$question,
    result = factor(
      ifelse(
        x$passed,
        results[1 + x$too_many_calls],
        "failed"
      ),
      results
    ),
    expected = sub(
      "^$",
      "no tool called",
      x$expected
    ),
    calls = sub(
      "^$",
      "no tool called",
      x$calls
    )
  )
  width <- max(
    nchar(
      c(
        "expected",
        as.character(
          runs$result
        )
      )
    )
  )
  failures_last <- order(
    tapply(
      as.integer(
        runs$result
      ),
      runs$group,
      max
    )
  )
  extra <- sum(
    runs$result == "passed with extra call(s)"
  )
  writeLines(
    c(
      result_line(
        "runs",
        "result",
        "tools the model called",
        width
      ),
      "",
      unlist(
        lapply(
          split(
            runs,
            runs$group
          )[failures_last],
          question_lines,
          width = width
        )
      ),
      paste0(
        sum(
          x$passed
        ),
        "/",
        nrow(
          x
        ),
        " runs passed",
        if (extra > 0) {
          paste0(
            ", ",
            extra,
            " with extra call(s)"
          )
        }
      )
    )
  )
  invisible(
    x
  )
}

question_lines <- function(
  runs,
  width
) {
  identical_runs <- split(
    runs,
    list(
      runs$calls,
      runs$result
    ),
    drop = TRUE
  )
  c(
    runs$question[1],
    vapply(
      identical_runs,
      function(same) {
        result_line(
          paste0(
            nrow(
              same
            ),
            "/",
            nrow(
              runs
            )
          ),
          same$result[1],
          one_call_per_line(
            same$calls[1],
            width
          ),
          width
        )
      },
      character(
        1
      )
    ),
    if (any(runs$result == "failed")) {
      result_line(
        "",
        "expected",
        runs$expected[1],
        width
      )
    },
    ""
  )
}

# Splits after the arguments of a call, which can hold a " + " of their own
one_call_per_line <- function(
  calls,
  width
) {
  gsub(
    "(?<=}) [+] ",
    paste0(
      "\n",
      result_line(
        "",
        "",
        "",
        width
      )
    ),
    calls,
    perl = TRUE
  )
}

result_line <- function(
  runs,
  result,
  calls,
  width
) {
  sprintf(
    "  %5s  %-*s  %s",
    runs,
    width,
    result,
    calls
  )
}
