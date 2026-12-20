tool_result <- function(
  value,
  returns,
  rows = NULL,
  output = NULL
) {
  if (identical(returns, "content") && inherits(value, "mordew_content")) {
    value <- list(
      value
    )
  }
  if (
    inherits(
      value,
      "error"
    )
  ) {
    message <- paste(
      conditionMessage(
        value
      ),
      collapse = "\n"
    )
    return(
      error_result(
        if (nzchar(message)) message else "The tool failed without saying why."
      )
    )
  }
  if (
    !has_kind(
      value,
      returns
    )
  ) {
    return(
      error_result(
        paste0(
          "The tool declares @mcpReturns ",
          returns,
          ", but returned class ",
          class(value)[[1]],
          "."
        )
      )
    )
  }
  content <- kind_content(
    value,
    returns,
    rows
  )
  if (is.null(output)) {
    return(
      list(
        content = content
      )
    )
  }
  structured <- jsonlite::fromJSON(
    content[[1]]$text,
    simplifyVector = FALSE
  )
  invalid <- if (is.null(names(structured))) {
    "The result must be an object."
  } else {
    validate_arguments(
      structured,
      output,
      "field"
    )
  }
  if (!is.null(invalid)) {
    return(
      error_result(
        paste0(
          "The tool returned a result that does not match its output schema: ",
          invalid
        )
      )
    )
  }
  list(
    content = content,
    structuredContent = structured
  )
}

kind_content <- function(
  value,
  returns,
  rows = NULL
) {
  switch(
    returns,
    html = ,
    text = text_content(
      paste(
        value,
        collapse = "\n"
      )
    ),
    json = text_content(
      as.character(
        jsonlite::toJSON(
          rapply(
            value,
            sanitize_text,
            classes = "character",
            how = "replace"
          ),
          auto_unbox = TRUE,
          digits = NA,
          na = "null",
          null = "null"
        )
      )
    ),
    table = text_content(
      table_text(
        value,
        rows
      )
    ),
    image = image_content(
      value
    ),
    content = lapply(
      unname(
        value
      ),
      unclass
    )
  )
}

image_content <- function(
  plot
) {
  if (inherits(plot, "recordedplot") && length(plot[[1]]) == 0) {
    stop(
      "The plot is empty: call grDevices::dev.control(\"enable\") before ",
      "drawing it, then grDevices::recordPlot().",
      call. = FALSE
    )
  }
  file <- tempfile(
    fileext = ".png"
  )
  on.exit(
    unlink(
      file
    )
  )
  render_png(
    plot,
    file
  )
  list(
    list(
      type = "image",
      data = file_base64(
        file
      ),
      mimeType = "image/png"
    )
  )
}

file_base64 <- function(
  path
) {
  base64(
    readBin(
      path,
      "raw",
      file.size(
        path
      )
    )
  )
}

base64 <- function(
  x
) {
  gsub(
    "\n",
    "",
    jsonlite::base64_enc(
      x
    ),
    fixed = TRUE
  )
}

render_png <- function(
  plot,
  file
) {
  grDevices::png(
    file,
    width = 800,
    height = 600,
    res = 96
  )
  on.exit(
    grDevices::dev.off()
  )
  if (
    inherits(
      plot,
      "ggplot"
    )
  ) {
    print(
      plot
    )
  } else {
    grDevices::replayPlot(
      plot
    )
  }
}

table_text <- function(
  table,
  rows
) {
  shown <- utils::head(
    table,
    if (is.null(rows)) 50L else rows
  )
  lines <- c(
    paste(
      markdown_cell(
        names(table)
      ),
      collapse = " | "
    ),
    paste(
      rep(
        "---",
        ncol(table)
      ),
      collapse = " | "
    ),
    do.call(
      paste,
      c(
        unname(
          lapply(
            shown,
            markdown_cell
          )
        ),
        sep = " | "
      )
    )
  )
  paste0(
    table_dimensions(
      table,
      shown
    ),
    "\n\n",
    paste0(
      "| ",
      lines,
      " |",
      collapse = "\n"
    )
  )
}

markdown_cell <- function(
  column
) {
  gsub(
    "\r?\n|\r",
    " ",
    gsub(
      "|",
      "\\|",
      cell_text(
        column
      ),
      fixed = TRUE
    )
  )
}

cell_text <- function(
  column
) {
  if (is.matrix(column)) {
    return(
      apply(
        column,
        1,
        function(row) {
          paste(
            cell_text(
              row
            ),
            collapse = ", "
          )
        }
      )
    )
  }
  if (inherits(column, "POSIXct")) {
    return(
      format(
        column,
        "%Y-%m-%d %H:%M:%S",
        usetz = TRUE
      )
    )
  }
  if (is.numeric(column)) {
    return(
      number_text(
        column
      )
    )
  }
  as.character(
    column
  )
}

table_dimensions <- function(
  table,
  shown
) {
  paste0(
    "Rows: ",
    nrow(table),
    if (nrow(shown) < nrow(table)) {
      paste0(
        " (first ",
        nrow(shown),
        " shown)"
      )
    },
    ". Columns: ",
    ncol(table),
    "."
  )
}

has_kind <- function(
  value,
  returns
) {
  switch(
    returns,
    html = ,
    text = is.character(
      value
    ),
    json = is.list(
      value
    ) &&
      !is.data.frame(
        value
      ),
    table = is.data.frame(
      value
    ),
    image = inherits(
      value,
      c(
        "ggplot",
        "recordedplot"
      )
    ),
    content = is.list(
      value
    ) &&
      !is.data.frame(
        value
      ) &&
      all(
        vapply(
          value,
          inherits,
          logical(1),
          "mordew_content"
        )
      )
  )
}

error_result <- function(
  message
) {
  list(
    content = text_content(
      message
    ),
    isError = TRUE
  )
}

text_content <- function(
  text
) {
  list(
    list(
      type = "text",
      text = sanitize_text(
        paste(
          text,
          collapse = "\n"
        )
      )
    )
  )
}

sanitize_text <- function(
  text
) {
  gsub(
    "[\\x01-\\x08\\x0B\\x0C\\x0E-\\x1F\\x7F]",
    "",
    gsub(
      "\\x1B\\[[0-9;?]*[ -/]*[@-~]",
      "",
      iconv(
        text,
        "UTF-8",
        "UTF-8",
        sub = "byte"
      ),
      perl = TRUE
    ),
    perl = TRUE
  )
}
