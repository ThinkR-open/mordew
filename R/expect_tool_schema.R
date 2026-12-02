#' Expect a tool definition to match its snapshot
#'
#' Snapshots the tool definition as `tools/list` sends it to clients: name,
#' title, description, input schema and annotations. Any change to the tool's
#' interface then shows up in review.
#'
#' @inheritParams call_tool
#'
#' @return The value of `testthat::expect_snapshot()`, invisibly.
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' expect_tool_schema(
#'   "longest_runs"
#' )
#' }
#' @export
expect_tool_schema <- function(
  tool,
  package = testthat::testing_package()
) {
  schema <- jsonlite::prettify(
    json_line(
      tool_definition(
        tool,
        package
      )
    )
  )
  testthat::expect_snapshot(
    cat(
      schema
    )
  )
}

stop_without_package <- function(
  package
) {
  if (!nzchar(package)) {
    stop(
      "`package` is empty: outside the tests of a package, give the name of the package to serve.",
      call. = FALSE
    )
  }
}

tool_definition <- function(
  tool,
  package
) {
  stop_without_package(
    package
  )
  definition <- asNamespace(
    package
  )$mordew_registry[[tool]]$tool
  if (is.null(definition)) {
    stop(
      "`",
      package,
      "` has no tool named `",
      tool,
      "`.",
      call. = FALSE
    )
  }
  definition
}
