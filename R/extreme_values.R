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
        }
      )
    },
    integer = list(
      schema$minimum,
      schema$maximum,
      .Machine$integer.max,
      -.Machine$integer.max
    ),
    number = list(
      schema$minimum,
      schema$maximum,
      largest_number,
      -largest_number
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
