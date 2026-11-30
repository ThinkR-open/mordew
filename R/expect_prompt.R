#' Expect a prompt to be got through an MCP client
#'
#' Gets the prompt with [get_prompt()], and expects the text of its
#' messages, one per line, to match `regexp`. A prompt that cannot be got,
#' an unknown name, invalid arguments or a function that fails, is an error.
#'
#' @inheritParams get_prompt
#' @param regexp Regular expression the text of the prompt must match, or
#'   `NULL`.
#' @param ... Passed to [get_prompt()].
#'
#' @return The result of `prompts/get`, invisibly.
#'
#' @export
expect_prompt <- function(
  prompt,
  args = list(),
  regexp = NULL,
  ...
) {
  result <- get_prompt(
    prompt,
    args,
    ...
  )
  expect_text(
    paste(
      unlist(
        lapply(
          result$messages,
          function(message) {
            message$content$text
          }
        )
      ),
      collapse = "\n"
    ),
    regexp,
    paste0(
      "prompt `",
      prompt,
      "`"
    )
  )
  invisible(
    result
  )
}
