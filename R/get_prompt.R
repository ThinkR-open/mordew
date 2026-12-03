#' Get a prompt through an MCP client
#'
#' Starts the package's MCP server in a separate R process and gets the
#' prompt over stdio, as an MCP client does: [call_tool()] for a prompt.
#'
#' @param prompt Name of the prompt.
#' @param args Named list of arguments, each a string.
#' @inheritParams call_tool
#'
#' @return The result of `prompts/get`: a list with `messages`.
#'
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' get_prompt(
#'   "review_run",
#'   list(
#'     run_id = "2025-03-01"
#'   )
#' )
#' }
#' @export
get_prompt <- function(
  prompt,
  args = list(),
  package = testthat::testing_package(),
  timeout = 90,
  answer = NULL,
  sample = NULL,
  roots = NULL
) {
  request_server(
    package,
    timeout,
    "prompts/get",
    named_call(
      prompt,
      args
    ),
    answer = answer,
    sample = sample,
    roots = roots
  )
}
