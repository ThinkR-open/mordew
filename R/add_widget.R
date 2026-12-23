#' Add a widget
#'
#' Creates, from templates, the function that draws the value of a tool as
#' an htmlwidget, such as a plotly chart, the page that shows it, with the
#' URI `ui://<package>/<name>_page`, and their test files. For a page of
#' your own, use [add_app()]. It adds htmlwidgets and htmltools to the
#' `Imports` of the package, which the server needs to send the widget. It
#' stops, and writes nothing, when one of these files already exists.
#'
#' @param name Name of the widget: a syntactic name that R does not already
#'   use, unlike `print` or `lm`.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the four files. Messages give the
#'   files created, the next step, and the tags to paste on the tool that
#'   shows the widget.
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
    "test-widget-page.R",
    page,
    page_name,
    mordew_wd
  )
  add_imports(
    mordew_wd,
    c(
      "htmlwidgets",
      "htmltools"
    )
  )
  say_created(
    c(
      widget,
      page,
      test_file(
        name,
        mordew_wd,
        "widget"
      ),
      test_file(
        page_name,
        mordew_wd,
        "app"
      )
    ),
    write_then_check(
      "the function, its test, and the title and description of the page"
    )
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

add_imports <- function(
  mordew_wd,
  packages
) {
  file <- file.path(
    mordew_wd,
    "DESCRIPTION"
  )
  fields <- colnames(
    read.dcf(
      file
    )
  )
  description <- read.dcf(
    file,
    keep.white = fields
  )
  imports <- trimws(
    strsplit(
      description[1, "Imports"],
      ","
    )[[1]]
  )
  missing <- setdiff(
    packages,
    sub(
      "[ (].*",
      "",
      imports
    )
  )
  if (length(missing) == 0) {
    return(
      invisible()
    )
  }
  description[1, "Imports"] <- paste0(
    "\n    ",
    paste(
      c(
        imports,
        missing
      ),
      collapse = ",\n    "
    )
  )
  write.dcf(
    description,
    file,
    keep.white = fields
  )
  writeLines(
    sub(
      " +$",
      "",
      readLines(
        file
      )
    ),
    file
  )
  message(
    "Added to the Imports of DESCRIPTION: ",
    paste(
      missing,
      collapse = ", "
    ),
    "."
  )
}
