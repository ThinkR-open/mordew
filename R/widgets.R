#' The page that draws the widget of a tool
#'
#' Gives the HTML of a page for an MCP App that draws the widget of
#' `@mcpWidget`: once the client sends it the result of the tool, it adds
#' the scripts and styles of the widget, then draws it. A resource with a
#' `ui://` URI and `@mcpReturns html` returns it.
#'
#' @return The HTML of the page, as one string.
#' @export
#' @examples
#' substr(
#'   widget_page(),
#'   1,
#'   15
#' )
widget_page <- function() {
  read_text(
    system.file(
      "apps",
      "widget.html",
      package = "mordew"
    )
  )
}

widget_parts <- function(
  widget
) {
  rendered <- htmltools::renderTags(
    widget
  )
  list(
    dependencies = lapply(
      htmltools::resolveDependencies(
        rendered$dependencies
      ),
      embed_dependency
    ),
    html = as.character(
      rendered$html
    )
  )
}

embed_dependency <- function(
  dependency
) {
  dir <- dependency$src$file
  if (!is.null(dependency$package)) {
    dir <- system.file(
      dir,
      package = dependency$package
    )
  }
  list(
    name = dependency$name,
    version = dependency$version,
    scripts = lapply(
      file.path(
        dir,
        dependency$script
      ),
      read_text
    ),
    styles = lapply(
      file.path(
        dir,
        dependency$stylesheet
      ),
      embed_style
    )
  )
}

read_text <- function(
  path
) {
  paste(
    readLines(
      path,
      warn = FALSE,
      encoding = "UTF-8"
    ),
    collapse = "\n"
  )
}

css_url <- "url\\((['\"]?)([^'\")]+)\\1\\)"

embed_style <- function(
  path
) {
  css <- read_text(
    path
  )
  urls <- gregexpr(
    css_url,
    css,
    perl = TRUE
  )
  regmatches(css, urls) <- list(
    vapply(
      regmatches(
        css,
        urls
      )[[1]],
      embed_url,
      "",
      dirname(
        path
      )
    )
  )
  css
}

embed_url <- function(
  url,
  dir
) {
  target <- sub(
    css_url,
    "\\2",
    url,
    perl = TRUE
  )
  if (
    grepl(
      "^([a-z]+:|//|#)",
      target
    )
  ) {
    return(
      url
    )
  }
  file <- file.path(
    dir,
    sub(
      "[?#].*$",
      "",
      target
    )
  )
  paste0(
    "url(\"data:",
    file_type(
      file
    ),
    ";base64,",
    jsonlite::base64_enc(
      readBin(
        file,
        "raw",
        file.size(
          file
        )
      )
    ),
    "\")"
  )
}

file_type <- function(
  file
) {
  type <- c(
    png = "image/png",
    jpg = "image/jpeg",
    jpeg = "image/jpeg",
    gif = "image/gif",
    svg = "image/svg+xml",
    woff = "font/woff",
    woff2 = "font/woff2",
    ttf = "font/ttf",
    eot = "application/vnd.ms-fontobject"
  )[tolower(
    tools::file_ext(
      file
    )
  )]
  if (is.na(type)) "application/octet-stream" else unname(type)
}
