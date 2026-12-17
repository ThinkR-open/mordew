assignment <- function(
  name,
  value
) {
  paste(
    name,
    "<-",
    ascii_code(
      as_code(
        value
      )
    )
  )
}

ascii_code <- function(
  code
) {
  points <- utf8ToInt(
    code
  )
  chars <- intToUtf8(
    points,
    multiple = TRUE
  )
  chars[points > 127] <- sprintf(
    "\\U{%x}",
    points[points > 127]
  )
  paste(
    chars,
    collapse = ""
  )
}

as_code <- function(
  x,
  indent = ""
) {
  if (!is.list(x)) {
    return(
      deparse(
        x
      )
    )
  }
  if (length(x) == 0) {
    return(
      if (is.null(names(x))) {
        "list()"
      } else {
        "structure(list(), names = character())"
      }
    )
  }
  inner <- paste0(
    indent,
    "  "
  )
  keys <- if (!is.null(names(x))) {
    paste0(
      vapply(
        lapply(
          names(x),
          as.name
        ),
        deparse,
        "",
        backtick = TRUE
      ),
      " = "
    )
  }
  paste0(
    "list(\n",
    paste0(
      inner,
      keys,
      vapply(
        x,
        as_code,
        "",
        indent = inner
      ),
      collapse = ",\n"
    ),
    "\n",
    indent,
    ")"
  )
}
