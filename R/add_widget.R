#' Add a widget
#'
#' Creates, from templates, the function that draws the value of a tool as
#' an htmlwidget, such as a plotly chart, the page that shows it, with the
#' URI `ui://<package>/<name>_page`, and their test files. For a page of
#' your own, use [add_app()]. It stops, and writes nothing, when one of
#' these files already exists.
#'
#' @param name Name of the widget: a syntactic name that R does not already
#'   use, unlike `print` or `lm`.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the four files. A message gives the tags
#'   to paste on the tool that shows the widget.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_widget(
#'   "plot_totals",
#'   mordew_wd = path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "R"
#'   )
#' )
#' @export
add_widget <- function(
  name,
  mordew_wd = get_mordew_wd()
) {
  page_name <- paste0(
    name,
    "_page"
  )
  widget <- function_file(
    name,
    mordew_wd,
    "widget"
  )
  page <- function_file(
    page_name,
    mordew_wd,
    "app"
  )
  package <- package_name(
    mordew_wd
  )
  fill_names(
    "widget.R",
    widget,
    "mordewwidget",
    name,
    package
  )
  fill_names(
    "test-widget.R",
    test_file(
      name,
      mordew_wd,
      "widget"
    ),
    "mordewwidget",
    name,
    package
  )
  fill_app(
    "widget-page.R",
    page,
    page_name,
    mordew_wd
  )
  show_tags(
    c(
      app_tag(
        page_name,
        mordew_wd
      ),
      paste(
        "@mcpWidget",
        name
      )
    )
  )
}
