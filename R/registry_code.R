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
    code <- deparse(
      x
    )
    if (is.double(x) && !identical(eval(str2lang(code)), x)) {
      code <- deparse(
        x,
        control = "digits17"
      )
    }
    return(
      code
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
        names(x),
        key_code,
        ""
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

key_code <- function(
  name
) {
  if (all(utf8ToInt(name) < 128)) {
    deparse(
      as.name(
        name
      ),
      backtick = TRUE
    )
  } else {
    deparse(
      name
    )
  }
}
