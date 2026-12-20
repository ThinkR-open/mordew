#' Call a tool through an MCP client
#'
#' Starts the package's MCP server in a separate R process and calls the tool
#' over stdio, as an MCP client does. A package loaded from source, as under
#' `devtools::test()`, is served in its development version through
#' `pkgload::load_all()`; an installed package, as under `R CMD check`, in its
#' installed version.
#'
#' @param tool Name of the tool.
#' @param args Named list of arguments.
#' @param package Package that serves the tool, by default the one being
#'   tested.
#' @param timeout Seconds to wait for each answer of the server: longer by
#'   default than the 60 seconds a server lets a call run, so that a call too
#'   long gets the error of the server.
#' @param task `TRUE` runs the tool as a task, through `tasks/result`. A tool
#'   tagged `@mcpTask required` always runs as one.
#' @param answer What the user answers when the tool asks before it runs
#'   (`@mcpConfirm`, `@mcpElicit`): a named list of the fields of the form,
#'   accepted, `list()` to accept a confirmation, or `"decline"` or
#'   `"cancel"`, also the answer to every form of [ask()]: one answer
#'   serves every form the tool asks. `NULL` calls as a client that cannot
#'   ask the user.
#' @param sample The text the model of the client writes when the tool asks
#'   for one (`@mcpSample`, [input_sample()]). `NULL` calls as a client that
#'   cannot sample.
#' @param roots The URIs of the roots of the client, a character vector, when
#'   the tool asks for them ([input_roots()]). `NULL` calls as a client
#'   without roots.
#'
#' @return The tool result: a list with `content` and `isError`.
#'
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' result <- call_tool(
#'   "longest_runs",
#'   list(
#'     n = 3
#'   )
#' )
#' result$content[[1]]$text
#' }
#' @export
call_tool <- function(
  tool,
  args = list(),
  package = testthat::testing_package(),
  timeout = 90,
  task = FALSE,
  answer = NULL,
  sample = NULL,
  roots = NULL
) {
  client <- start_server(
    package,
    timeout = timeout,
    answer = answer,
    sample = sample,
    roots = roots
  )
  on.exit(
    client_stop(
      client
    )
  )
  result <- request_tool(
    client,
    tool,
    args,
    task
  )
  result$isError <- isTRUE(
    result$isError
  )
  result
}
