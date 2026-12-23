#' Add an MCP App
#'
#' Creates, from templates, the page of an MCP App in
#' `inst/app/<name>.html`, the resource that serves it, with the URI
#' `ui://<package>/<name>`, and its test file. The page already talks to
#' the client, and shows the result of the tool as text: its `draw()`
#' function is the one to write. To draw an htmlwidget without writing
#' JavaScript, use [add_widget()]. It stops, and writes nothing, when one
#' of these files already exists.
#'
#' @param name Name of the app: a syntactic name that R does not already
#'   use, unlike `print` or `lm`.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the three files. Messages give the
#'   files created, the next step, and the tag to paste on the tool that
#'   shows the page.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_app(
#'   "year_chart",
#'   mordew_wd = path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "inst",
#'     "app"
#'   )
#' )
#' @export
add_app <- function(
  name,
  mordew_wd = get_mordew_wd()
) {
  app <- function_file(
    name,
    mordew_wd,
    "app"
  )
  page <- file.path(
    mordew_wd,
    "inst",
    "app",
    paste0(
      name,
      ".html"
    )
  )
  refuse_existing(
    page
  )
  fill_names(
    "app.html",
    page,
    "mordewapp",
    name,
    package_name(
      mordew_wd
    )
  )
  fill_app(
    "app.R",
    "test-app.R",
    app,
    name,
    mordew_wd
  )
  say_created(
    c(
      app,
      page,
      test_file(
        name,
        mordew_wd,
        "app"
      )
    ),
    write_then_check(
      "the title, the description and draw()"
    )
  )
  show_tags(
    app_tag(
      name,
      mordew_wd
    )
  )
}

fill_app <- function(
  template,
  test_template,
  to,
  name,
  mordew_wd
) {
  package <- package_name(
    mordew_wd
  )
  fill_names(
    template,
    to,
    "mordewapp",
    name,
    package
  )
  fill_names(
    test_template,
    test_file(
      name,
      mordew_wd,
      "app"
    ),
    "mordewapp",
    name,
    package
  )
}

app_tag <- function(
  name,
  mordew_wd
) {
  paste0(
    "@mcpApp ui://",
    package_name(
      mordew_wd
    ),
    "/",
    name
  )
}

show_tags <- function(
  tags
) {
  message(
    "Paste on the tool that shows the page:\n",
    paste0(
      "#' ",
      tags,
      collapse = "\n"
    )
  )
}
