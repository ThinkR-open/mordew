validate_arguments <- function(
  arguments,
  schema,
  label = "argument",
  path = NULL
) {
  misnamed <- c(
    name_problem(
      "Repeated",
      names(arguments)[duplicated(names(arguments))],
      label,
      path
    ),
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
  rules <- argument_rules()
  for (name in names(rules)) {
    limit <- property[[name]]
    rule <- rules[[name]]
    if (!is.null(limit) && !rule$holds(value, limit)) {
      return(
        rule$says(
          limit
        )
      )
    }
  }
}

number_text <- function(
  x
) {
  trimws(
    formatC(
      x,
      format = "fg",
      digits = 15
    )
  )
}

argument_rules <- function() {
  list(
    minimum = list(
      holds = function(value, limit) value >= limit,
      says = function(limit) {
        paste(
          "be at least",
          number_text(
            limit
          )
        )
      }
    ),
    maximum = list(
      holds = function(value, limit) value <= limit,
      says = function(limit) {
        paste(
          "be at most",
          number_text(
            limit
          )
        )
      }
    ),
    pattern = list(
      holds = function(value, limit) {
        grepl(
          limit,
          value,
          perl = TRUE
        )
      },
      says = function(limit) {
        paste(
          "match the pattern",
          limit
        )
      }
    ),
    minLength = list(
      holds = function(value, limit) nchar(value) >= limit,
      says = function(limit) {
        paste(
          "be at least",
          count_items(
            limit,
            "character"
          ),
          "long"
        )
      }
    ),
    maxLength = list(
      holds = function(value, limit) nchar(value) <= limit,
      says = function(limit) {
        paste(
          "be at most",
          count_items(
            limit,
            "character"
          ),
          "long"
        )
      }
    ),
    format = list(
      holds = valid_format,
      says = function(limit) {
        paste(
          "be a valid",
          limit
        )
      }
    ),
    minItems = list(
      holds = function(value, limit) length(value) >= limit,
      says = function(limit) {
        paste(
          "have at least",
          count_items(
            limit
          )
        )
      }
    ),
    maxItems = list(
      holds = function(value, limit) length(value) <= limit,
      says = function(limit) {
        paste(
          "have at most",
          count_items(
            limit
          )
        )
      }
    )
  )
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
      "^[0-9]{4}-[0-9]{2}-[0-9]{2}T([01][0-9]|2[0-3]):[0-5][0-9]:([0-5][0-9]|60)([.][0-9]+)?(Z|[+-]([01][0-9]|2[0-3]):[0-5][0-9])$",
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
  n,
  item = "item"
) {
  paste0(
    n,
    " ",
    item,
    if (n != 1) "s"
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

present_arguments <- function(
  params,
  schema
) {
  arguments <- as.list(
    params[["arguments"]]
  )
  arguments[
    !vapply(arguments, is.null, logical(1)) |
      names(arguments) %in% schema$required
  ]
}
