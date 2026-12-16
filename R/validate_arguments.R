validate_arguments <- function(
  arguments,
  schema,
  label = "argument",
  path = NULL
) {
  misnamed <- c(
    name_problem(
      "Unknown",
      setdiff(
        names(arguments),
        names(schema$properties)
      ),
      label,
      path
    ),
    name_problem(
      "Missing",
      setdiff(
        schema$required,
        names(arguments)
      ),
      label,
      path
    )
  )
  if (!is.null(misnamed)) {
    return(
      misnamed[[1]]
    )
  }
  for (name in names(arguments)) {
    problem <- value_problem(
      arguments[[name]],
      schema$properties[[name]],
      label,
      field_path(
        path,
        name
      )
    )
    if (!is.null(problem)) {
      return(
        problem
      )
    }
  }
}

name_problem <- function(
  problem,
  names,
  label,
  path
) {
  if (length(names) > 0) {
    paste0(
      problem,
      " ",
      label,
      " `",
      field_path(
        path,
        names[[1]]
      ),
      "`."
    )
  }
}

field_path <- function(
  path,
  name
) {
  paste(
    c(
      path,
      name
    ),
    collapse = "."
  )
}

value_problem <- function(
  value,
  schema,
  label,
  path
) {
  problem <- argument_problem(
    value,
    schema
  )
  if (!is.null(problem)) {
    return(
      paste0(
        toupper(
          substring(
            label,
            1,
            1
          )
        ),
        substring(
          label,
          2
        ),
        " `",
        path,
        "` must ",
        problem,
        "."
      )
    )
  }
  if (schema_type(schema) == "object") {
    return(
      validate_arguments(
        value,
        schema,
        label,
        path
      )
    )
  }
  if (schema_type(schema) == "array") {
    for (i in seq_along(value)) {
      problem <- value_problem(
        value[[i]],
        schema$items,
        label,
        paste0(
          path,
          "[",
          i - 1,
          "]"
        )
      )
      if (!is.null(problem)) {
        return(
          problem
        )
      }
    }
  }
}

argument_problem <- function(
  value,
  property
) {
  type <- schema_type(
    property
  )
  if (
    !has_type(
      value,
      type
    )
  ) {
    if (
      type == "integer" && has_type(value, "number") && value == round(value)
    ) {
      return(
        paste(
          "be an integer between",
          -.Machine$integer.max,
          "and",
          .Machine$integer.max
        )
      )
    }
    return(
      paste(
        "be of type",
        type
      )
    )
  }
  choices <- c(
    property$enum,
    lapply(
      c(
        property$oneOf,
        property$anyOf
      ),
      `[[`,
      "const"
    )
  )
  if (length(choices) > 0 && !value %in% choices) {
    return(
      paste(
        "be one of:",
        paste(
          choices,
          collapse = ", "
        )
      )
    )
  }
  if (!is.null(property$minimum) && value < property$minimum) {
    return(
      paste(
        "be at least",
        property$minimum
      )
    )
  }
  if (!is.null(property$maximum) && value > property$maximum) {
    return(
      paste(
        "be at most",
        property$maximum
      )
    )
  }
  if (
    !is.null(property$pattern) &&
      !grepl(
        property$pattern,
        value,
        perl = TRUE
      )
  ) {
    return(
      paste(
        "match the pattern",
        property$pattern
      )
    )
  }
  if (!is.null(property$minLength) && nchar(value) < property$minLength) {
    return(
      paste(
        "be at least",
        property$minLength,
        "characters long"
      )
    )
  }
  if (!is.null(property$maxLength) && nchar(value) > property$maxLength) {
    return(
      paste(
        "be at most",
        property$maxLength,
        "characters long"
      )
    )
  }
  if (
    !is.null(property$format) &&
      !valid_format(
        value,
        property$format
      )
  ) {
    return(
      paste(
        "be a valid",
        property$format
      )
    )
  }
  if (!is.null(property$minItems) && length(value) < property$minItems) {
    return(
      paste(
        "have at least",
        count_items(
          property$minItems
        )
      )
    )
  }
  if (!is.null(property$maxItems) && length(value) > property$maxItems) {
    return(
      paste(
        "have at most",
        count_items(
          property$maxItems
        )
      )
    )
  }
}

schema_type <- function(
  schema
) {
  if (is.null(schema$type)) "string" else schema$type
}

valid_format <- function(
  value,
  format
) {
  switch(
    format,
    email = grepl(
      "^[^@[:space:]]+@[^@[:space:]]+$",
      value
    ),
    uri = grepl(
      "^[A-Za-z][A-Za-z0-9+.-]*:[^[:space:]]+$",
      value
    ),
    date = grepl(
      "^[0-9]{4}-[0-9]{2}-[0-9]{2}$",
      value
    ) &&
      !is.na(
        as.Date(
          value,
          "%Y-%m-%d"
        )
      ),
    "date-time" = grepl(
      "^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}([.][0-9]+)?(Z|[+-][0-9]{2}:[0-9]{2})$",
      value,
      ignore.case = TRUE
    ) &&
      valid_format(
        substr(
          value,
          1,
          10
        ),
        "date"
      )
  )
}

count_items <- function(
  n
) {
  paste(
    n,
    if (n == 1) "item" else "items"
  )
}

has_type <- function(
  value,
  type
) {
  switch(
    type,
    string = is.character(
      value
    ),
    integer = is.numeric(
      value
    ) &&
      value ==
        round(
          value
        ) &&
      abs(
        value
      ) <=
        .Machine$integer.max,
    number = is.numeric(
      value
    ) &&
      is.finite(
        value
      ),
    boolean = is.logical(
      value
    ),
    array = is.list(
      value
    ) &&
      is.null(
        names(
          value
        )
      ),
    object = is.list(
      value
    ) &&
      !is.null(
        names(
          value
        )
      )
  )
}
