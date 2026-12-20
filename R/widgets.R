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
  need_package(
    "htmltools",
    "A tool tagged `@mcpWidget`"
  )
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
  unsent <- c(
    names(
      Filter(
        Negate(
          is.null
        ),
        dependency[c(
          "head",
          "meta",
          "attachment"
        )]
      )
    ),
    sprintf(
      "a script of type %s",
      as.character(
        file_names(
          dependency$script,
          "type"
        )
      )
    )
  )
  if (length(unsent) > 0) {
    stop(
      "The dependency `",
      dependency$name,
      "` of the widget has ",
      unsent[[1]],
      ", which the page of a widget cannot take.",
      call. = FALSE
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
  unlist(
    lapply(
      files,
      function(file) {
        if (is.list(file)) {
          file[[field]]
        } else if (field != "type") {
          file
        }
      }
    )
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

css_url <- "url\\(\\s*(['\"]?)([^'\")]*?)\\1\\s*\\)"

css_import <- "@import\\s+(?:url\\(\\s*)?(['\"]?)([^'\")\\s;]+)\\1\\s*\\)?\\s*;"

embed_style <- function(
  path
) {
  css <- replace_matches(
    read_text(
      path
    ),
    css_import,
    embed_import,
    path
  )
  replace_matches(
    css,
    css_url,
    embed_url,
    path
  )
}

replace_matches <- function(
  css,
  pattern,
  embed,
  path
) {
  found <- gregexpr(
    pattern,
    css,
    perl = TRUE
  )
  regmatches(css, found) <- list(
    vapply(
      regmatches(
        css,
        found
      )[[1]],
      embed,
      "",
      dirname(
        path
      ),
      basename(
        path
      )
    )
  )
  css
}

embed_import <- function(
  statement,
  dir,
  style
) {
  file <- local_file(
    sub(
      css_import,
      "\\2",
      statement,
      perl = TRUE
    ),
    dir,
    style
  )
  if (is.null(file)) {
    return(
      statement
    )
  }
  embed_style(
    file
  )
}

embed_url <- function(
  url,
  dir,
  style = NULL
) {
  target <- sub(
    css_url,
    "\\2",
    url,
    perl = TRUE
  )
  file <- local_file(
    target,
    dir,
    style
  )
  if (is.null(file)) {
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
    file_base64(
      file
    ),
    sub(
      "^[^#]*",
      "",
      target
    ),
    "\")"
  )
}

local_file <- function(
  target,
  dir,
  style
) {
  if (
    grepl(
      "^([a-z]+:|//|#)",
      target
    )
  ) {
    return(
      NULL
    )
  }
  file <- file.path(
    dir,
    utils::URLdecode(
      sub(
        "[?#].*$",
        "",
        target
      )
    )
  )
  if (file.exists(file)) {
    return(
      file
    )
  }
  log_message(
    paste0(
      "The style `",
      style,
      "` of a widget names `",
      target,
      "`, which is not found."
    ),
    "warning"
  )
  NULL
}

file_type <- function(
  file
) {
  type <- c(
    image_types,
    woff = "font/woff",
    woff2 = "font/woff2",
    ttf = "font/ttf",
    otf = "font/otf",
    eot = "application/vnd.ms-fontobject"
  )[tolower(
    tools::file_ext(
      file
    )
  )]
  if (is.na(type)) "application/octet-stream" else unname(type)
}
