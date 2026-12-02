call_matches <- function(
  expected,
  actual
) {
  identical(
    expected$tool,
    actual$tool
  ) &&
    setequal(
      names(
        expected$args
      ),
      names(
        actual$args
      )
    ) &&
    all(
      vapply(
        names(
          expected$args
        ),
        function(name) {
          arg_matches(
            expected$args[[name]],
            actual$args[[name]]
          )
        },
        logical(
          1
        )
      )
    )
}

arg_matches <- function(
  expected,
  actual
) {
  if (
    inherits(
      expected,
      "partial"
    )
  ) {
    return(
      is_string(
        actual
      ) &&
        nzchar(
          actual
        ) &&
        grepl(
          tolower(
            actual
          ),
          tolower(
            expected
          ),
          fixed = TRUE
        )
    )
  }
  identical(
    as.character(
      as_doubles(
        expected
      )
    ),
    as.character(
      as_doubles(
        actual
      )
    )
  )
}

as_doubles <- function(
  x
) {
  rapply(
    list(
      x
    ),
    as.double,
    classes = "integer",
    how = "replace"
  )[[1]]
}
