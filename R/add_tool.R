#' Add a tool
#'
#' Creates the tool file and its test file from templates. It stops, and
#' writes nothing, when one of these files already exists.
#'
#' @param name Name of the tool: a syntactic name that R does not already
#'   use, unlike `print` or `lm`.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the two files. A message gives the
#'   files created and the next step.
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
    test_file(
      name,
      mordew_wd,
      "tool"
    ),
    "mordewtool",
    name
  )
  say_created(
    c(
      tool,
      test_file(
        name,
        mordew_wd,
        "tool"
      )
    ),
    write_then_check(
      "the title, the description, the arguments, the body and the tests"
    )
  )
}
