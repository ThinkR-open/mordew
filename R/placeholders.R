placeholders <- function(
  text
) {
  sub(
    "^[{](.*)[}]$",
    "\\1",
    regmatches(
      text,
      gregexpr(
        "[{][A-Za-z0-9._]+[}]",
        text
      )
    )[[1]]
  )
}

uri_variables <- function(
  uri
) {
  regmatches(
    uri,
    gregexpr(
      "(?<=\\{)[^{}]*(?=\\})",
      uri,
      perl = TRUE
    )
  )[[1]]
}
