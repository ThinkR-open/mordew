largest_number <- 1.79769313486231e308

extreme_values <- function(
  schema
) {
  candidates <- switch(
    schema$type,
    string = if (is.null(schema$enum)) {
      list(
        "",
        strrep(
          "a",
          1e5
        ),
        if (!is.null(schema$minLength)) {
          strrep(
            "a",
            schema$minLength
          )
        },
        if (!is.null(schema$maxLength)) {
          strrep(
            "a",
            schema$maxLength
          )
        },
        "caf\u00e9 \u2615",
        "a\nb",
        "'\"",
        "../../etc/passwd",
        format_extremes[[c(
          schema$format,
          "none"
        )[[1]]]]
      )
    },
    integer = list(
      schema$minimum,
      schema$maximum,
      .Machine$integer.max,
      -.Machine$integer.max,
      0L,
      -1L
    ),
    number = list(
      schema$minimum,
      schema$maximum,
      largest_number,
      -largest_number,
      0,
      -1
    )
  )
  candidates <- unique(
    unlist(
      lapply(
        candidates,
        as.list
      ),
      recursive = FALSE
    )
  )
  Filter(
    function(value) {
      !is.null(
        value
      ) &&
        is.null(
          argument_problem(
            value,
            schema
          )
        )
    },
    candidates
  )
}

format_extremes <- list(
  none = NULL,
  date = c(
    "0001-01-01",
    "9999-12-31"
  ),
  "date-time" = c(
    "0001-01-01T00:00:00Z",
    "9999-12-31T23:59:59Z"
  ),
  email = "a@b",
  uri = "a:b"
)
