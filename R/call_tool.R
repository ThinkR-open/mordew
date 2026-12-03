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
#' @param transport Transport to the server: `"stdio"`.
#' @param package Package that serves the tool, by default the one being
#'   tested.
#' @param timeout Seconds to wait for each answer of the server, with the
#'   `"mordew"` client: longer by default than the 60 seconds a server lets
#'   a call run, so that a call too long gets the error of the server.
#' @param client MCP client that calls the tool: `"mordew"`, its own, or
#'   `"inspector"`, the MCP Inspector run through `npx`, which needs Node.js. A
#'   client written by others checks that the server is understood beyond
#'   `{mordew}`'s own reading of the protocol. `"inspector"` is not supported
#'   on Windows yet.
#' @param task `TRUE` runs the tool as a task, through `tasks/result`, with
#'   the `"mordew"` client. A tool tagged `@mcpTask required` always runs as
#'   one.
#' @param answer What the user answers when the tool asks before it runs
#'   (`@mcpConfirm`, `@mcpElicit`), with the `"mordew"` client: a named list
#'   of the fields of the form, accepted, `list()` to accept a confirmation,
#'   or `"decline"` or `"cancel"`, also the answer to every form of
#'   [ask()]. `NULL` calls as a client that cannot ask the user.
#' @param sample The text the model of the client writes when the tool asks
#'   for one (`@mcpSample`, [input_sample()]), with the `"mordew"` client.
#'   `NULL` calls as a client that cannot sample.
#' @param roots The URIs of the roots of the client, a character vector, when
#'   the tool asks for them ([input_roots()]), with the `"mordew"` client.
#'   `NULL` calls as a client without roots.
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
  transport = "stdio",
  package = testthat::testing_package(),
  timeout = 90,
  client = c(
    "mordew",
    "inspector"
  ),
  task = FALSE,
  answer = NULL,
  sample = NULL,
  roots = NULL
) {
  match.arg(
    transport,
    "stdio"
  )
  result <- switch(
    match.arg(
      client
    ),
    mordew = mordew_call(
      tool,
      args,
      package,
      timeout,
      task,
      answer,
      sample,
      roots
    ),
    inspector = inspector_call(
      tool,
      args,
      package
    )
  )
  result$isError <- isTRUE(
    result$isError
  )
  result
}

mordew_call <- function(
  tool,
  args,
  package,
  timeout,
  task,
  answer,
  sample,
  roots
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
  request_tool(
    client,
    tool,
    args,
    task
  )
}

inspector_call <- function(
  tool,
  args,
  package
) {
  if (on_windows()) {
    stop(
      "The MCP Inspector client is not supported on Windows yet.",
      call. = FALSE
    )
  }
  run <- processx::run(
    "npx",
    c(
      "-y",
      "@modelcontextprotocol/inspector@2.16.0",
      "--cli",
      "--method",
      "tools/call",
      "--tool-name",
      tool,
      "--tool-args-json",
      json_line(
        if (length(args) == 0) empty_object() else args
      ),
      "--",
      rscript(),
      server_args(
        package,
        find.package(
          package
        )
      )
    ),
    error_on_status = FALSE,
    env = c(
      "current",
      NODE_DISABLE_COMPILE_CACHE = "1"
    )
  )
  if (run$status != 0) {
    stop(
      "The MCP Inspector failed: ",
      utils::tail(
        strsplit(
          run$stderr,
          "\n"
        )[[1]],
        1
      ),
      call. = FALSE
    )
  }
  jsonlite::fromJSON(
    run$stdout,
    simplifyVector = FALSE
  )
}
