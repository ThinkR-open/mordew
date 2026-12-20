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

widget_meta <- function(
  widget,
  value,
  envir
) {
  tryCatch(
    list(
      "mordew/widget" = widget_parts(
        do.call(
          widget,
          list(
            value
          ),
          envir = envir
        )
      )
    ),
    error = function(error) {
      log_message(
        paste0(
          "The widget `",
          widget,
          "` failed: ",
          conditionMessage(
            error
          )
        ),
        "error"
      )
      NULL
    }
  )
}

widget_parts <- function(
  widget
) {
  if (is.null(widget)) {
    stop(
      "A widget function returns an htmlwidget or HTML tags, not NULL.",
      call. = FALSE
    )
  }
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
  if (is.null(dir)) {
    stop(
      "The dependency `",
      dependency$name,
      "` of the widget has no local files: a widget is sent with its scripts and styles, read from files.",
      call. = FALSE
    )
  }
  if (!is.null(dependency$package)) {
    dir <- system.file(
      dir,
      package = dependency$package
    )
  }
  files <- c(
    file_names(
      dependency$script,
      "src"
    ),
    file_names(
      dependency$stylesheet,
      "href"
    )
  )
  missing <- files[
    !file.exists(
      file.path(
        dir,
        files
      )
    )
  ]
  if (length(missing) > 0) {
    stop(
      "The dependency `",
      dependency$name,
      "` of the widget has no file `",
      missing[[1]],
      "`.",
      call. = FALSE
    )
  }
  list(
    name = dependency$name,
    version = dependency$version,
    scripts = lapply(
      file.path(
        dir,
        file_names(
          dependency$script,
          "src"
        )
      ),
      read_text
    ),
    styles = lapply(
      file.path(
        dir,
        file_names(
          dependency$stylesheet,
          "href"
        )
      ),
      embed_style
    )
  )
}

file_names <- function(
  files,
  field
) {
  if (is.list(files) && !is.null(names(files))) {
    files <- list(
      files
    )
  }
  vapply(
    files,
    function(file) {
      if (is.list(file)) file[[field]] else file
    },
    "",
    USE.NAMES = FALSE
  )
}

read_text <- function(
  path
) {
  text <- paste(
    readLines(
      path,
      warn = FALSE,
      encoding = "UTF-8"
    ),
    collapse = "\n"
  )
  if (!validUTF8(text)) {
    stop(
      "The file `",
      basename(
        path
      ),
      "` of a widget is not UTF-8.",
      call. = FALSE
    )
  }
  text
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
  if (!file.exists(file)) {
    return(
      url
    )
  }
  paste0(
    "url(\"data:",
    file_type(
      file
    ),
    ";base64,",
    base64(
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
    image_types,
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
