#' Add a resource
#'
#' Creates the resource file and its test file from templates. Its URI is
#' `<package>://<name>`. It stops, and writes nothing, when one of these
#' files already exists.
#'
#' @param name Name of the resource: a syntactic name that R does not already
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
#' add_resource(
#'   "surfaces",
#'   mordew_wd = path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "R"
#'   )
#' )
#' @export
add_resource <- function(
  name,
  mordew_wd = get_mordew_wd()
) {
  resource <- function_file(
    name,
    mordew_wd,
    "resource"
  )
  package <- package_name(
    mordew_wd
  )
  fill_names(
    "resource.R",
    resource,
    "mordewresource",
    name,
    package
  )
  fill_names(
    "test-resource.R",
    test_file(
      name,
      mordew_wd,
      "resource"
    ),
    "mordewresource",
    name,
    package
  )
  say_created(
    c(
      resource,
      test_file(
        name,
        mordew_wd,
        "resource"
      )
    ),
    write_then_check(
      "the title, the description, the content and the test"
    )
  )
}

fill_names <- function(
  template,
  to,
  placeholder,
  name,
  package
) {
  fill_template(
    system.file(
      "templates",
      template,
      package = "mordew"
    ),
    to,
    placeholder,
    name
  )
  fill_template(
    to,
    to,
    "mordewexample",
    package
  )
}
