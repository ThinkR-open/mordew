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
    json_value(
      expected
    ),
    json_value(
      actual
    )
  )
}

json_value <- function(
  x
) {
  if (is.list(x) || length(x) != 1 || !is.null(names(x))) {
    x <- lapply(
      as.list(
        x
      ),
      json_value
    )
    if (!is.null(names(x))) {
      x <- x[order(
        names(
          x
        )
      )]
    }
    return(
      x
    )
  }
  if (is.integer(x)) as.double(x) else x
}
