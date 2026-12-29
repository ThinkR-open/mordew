#' Complete an argument through an MCP client
#'
#' Starts the package's MCP server in a separate R process and asks it for
#' the values of an argument over stdio, as an MCP client does while the
#' user types: [call_tool()] for a completion (`@mcpComplete`).
#'
#' @param ref Name of the prompt, or URI template of the resource template.
#' @param argument Name of the argument of the prompt, or of the variable of
#'   the template.
#' @param value Text typed so far.
#' @param context Named list of the arguments already filled, each a string.
#' @inheritParams call_tool
#'
#' @return The values of the completion, a character vector: the first 100.
#'
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' complete_argument(
#'   "runlog://surfaces/{name}",
#'   "name",
#'   "tr"
#' )
#' }
#' @export
complete_argument <- function(
  ref,
  argument,
  value,
  context = list(),
  package = testthat::testing_package(),
  timeout = 90
) {
  as.character(
    unlist(
      request_server(
        package,
        timeout,
        "completion/complete",
        list(
          ref = completion_ref(
            ref
          ),
          argument = list(
            name = argument,
            value = value
          ),
          context = list(
            arguments = call_arguments(
              context
            )
          )
        )
      )$completion$values
    )
  )
}

completion_ref <- function(
  ref
) {
  if (grepl(":", ref, fixed = TRUE)) {
    return(
      list(
        type = "ref/resource",
        uri = ref
      )
    )
  }
  list(
    type = "ref/prompt",
    name = ref
  )
}
