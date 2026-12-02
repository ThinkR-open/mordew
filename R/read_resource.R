#' Read a resource through an MCP client
#'
#' Starts the package's MCP server in a separate R process and reads the
#' resource over stdio, as an MCP client does: [call_tool()] for a resource.
#'
#' @param uri URI of the resource.
#' @inheritParams call_tool
#'
#' @return The result of `resources/read`: a list with `contents`.
#'
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' read_resource(
#'   "runlog://surfaces"
#' )
#' }
#' @export
read_resource <- function(
  uri,
  package = testthat::testing_package(),
  timeout = 30,
  answer = NULL,
  sample = NULL,
  roots = NULL
) {
  request_server(
    package,
    timeout,
    "resources/read",
    list(
      uri = uri
    ),
    answer = answer,
    sample = sample,
    roots = roots
  )
}
