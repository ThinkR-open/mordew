#' Stop when a case fails too often
#'
#' Computes the pass rate of each case of [run_evals()] and stops, listing
#' them, when some fall below `min`. A rate per case, not overall: a case
#' that always fails cannot hide among cases that pass.
#'
#' @param results Results of [run_evals()].
#' @param min Lowest pass rate accepted for each case, between 0 and 1.
#'
#' @return `results`, invisibly.
#'
#' @examples
#' results <- data.frame(
#'   question = "Show me my long runs in 2024.",
#'   run = 1:2,
#'   passed = c(
#'     TRUE,
#'     TRUE
#'   )
#' )
#' assert_pass_rate(
#'   results
#' )
#' @export
assert_pass_rate <- function(
  results,
  min = 0.8
) {
  if (!is.numeric(min) || length(min) != 1 || min < 0 || min > 1) {
    stop(
      "`min` is a pass rate, between 0 and 1.",
      call. = FALSE
    )
  }
  if (length(results$passed) == 0) {
    stop(
      "`results` has no run to check.",
      call. = FALSE
    )
  }
  key <- case_key(
    results
  )
  questions <- tapply(
    results$question,
    key,
    `[`,
    1
  )
  passed <- tapply(
    results$passed,
    key,
    sum
  )
  total <- tapply(
    results$passed,
    key,
    length
  )
  below <- passed / total < min
  if (any(below)) {
    stop(
      "Cases below a pass rate of ",
      100 * min,
      "%:\n",
      runs_text(
        questions[below],
        passed[below],
        total[below]
      ),
      call. = FALSE
    )
  }
  if (any(results$too_many_calls)) {
    extra <- tapply(
      results$too_many_calls,
      key,
      sum
    )
    message(
      "Runs with more calls than the longest answer:\n",
      runs_text(
        questions[extra > 0],
        extra[extra > 0],
        total[extra > 0]
      )
    )
  }
  invisible(
    results
  )
}

runs_text <- function(
  questions,
  counted,
  total
) {
  paste0(
    questions,
    " (",
    counted,
    "/",
    total,
    " runs)",
    collapse = "\n"
  )
}

case_key <- function(
  results
) {
  if (is.null(results$case)) results$question else results$case
}
