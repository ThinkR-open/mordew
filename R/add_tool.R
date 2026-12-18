#' Add a tool
#'
#' Creates the tool file and its test file from templates.
#'
#' @param name Name of the tool.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the two files.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_tool(
#'   "longest_runs",
#'   mordew_wd = path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "R"
#'   )
#' )
#' @export
add_tool <- function(
  name,
  mordew_wd = get_mordew_wd()
) {
  tool <- function_file(
    name,
    mordew_wd,
    "tool"
  )
  fill_template(
    system.file(
      "templates",
      "tool.R",
      package = "mordew"
    ),
    tool,
    "mordewtool",
    name
  )
  fill_template(
    system.file(
      "templates",
      "test-tool.R",
      package = "mordew"
    ),
    file.path(
      mordew_wd,
      "tests",
      "testthat",
      paste0(
        "test-tool_",
        name,
        ".R"
      )
    ),
    "mordewtool",
    name
  )
}
