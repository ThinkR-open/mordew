#' Expect a tool to return an error result
#'
#' Calls the tool with [call_tool()] and expects an `isError` result: the error
#' the model reads, not a crash of the server.
#'
#' @inheritParams call_tool
#' @param regexp Regular expression the error message must match, or `NULL`.
#' @param ... Passed to [call_tool()].
#'
#' @return The tool result, invisibly.
#'
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' expect_tool_error(
#'   "longest_runs",
#'   list(
#'     n = -1
#'   ),
#'   "at least"
#' )
#' }
#' @export
expect_tool_error <- function(
  tool,
  args = list(),
  regexp = NULL,
  ...
) {
  check_regexp(
    regexp
  )
  result <- call_tool(
    tool,
    args,
    ...
  )
  error <- first_text(
    result
  )
  unsafe <- unsafe_answer(
    result
  )
  testthat::expect(
    result$isError &&
      is.null(unsafe) &&
      (is.null(
        regexp
      ) ||
        isTRUE(
          grepl(
            regexp,
            error
          )
        )),
    if (!is.null(unsafe)) {
      paste0(
        "Tool `",
        tool,
        "` did not return an error of its own:\n",
        unsafe
      )
    } else if (result$isError) {
      paste0(
        "The error of tool `",
        tool,
        "` does not match `",
        regexp,
        "`:\n",
        error
      )
    } else {
      paste0(
        "Tool `",
        tool,
        "` did not return an error."
      )
    }
  )
  invisible(
    result
  )
}

first_text <- function(
  result
) {
  if (length(result$content) > 0) {
    result$content[[1]]$text
  }
}

unsafe_answer <- function(
  result
) {
  text <- first_text(
    result
  )
  if (
    isTRUE(result$isError) &&
      is.character(text) &&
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
