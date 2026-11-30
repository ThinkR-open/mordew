new_type <- function(
  .required,
  ...
) {
  list(
    schema = Filter(
      length,
      list(
        ...
      )
    ),
    required = .required
  )
}

type_string <- function(
  pattern = NULL,
  format = NULL,
  min_length = NULL,
  max_length = NULL,
  required = TRUE,
  description = NULL
) {
  formats <- c(
    "email",
    "uri",
    "date",
    "date-time"
  )
  if (!is.null(format) && !format %in% formats) {
    stop(
      "`format` must be one of: ",
      paste(
        formats,
        collapse = ", "
      ),
      ".",
      call. = FALSE
    )
  }
  new_type(
    required,
    type = "string",
    pattern = pattern,
    format = format,
    minLength = min_length,
    maxLength = max_length,
    description = description
  )
}

type_integer <- function(
  min = NULL,
  max = NULL,
  required = TRUE,
  description = NULL
) {
  new_type(
    required,
    type = "integer",
    minimum = min,
    maximum = max,
    description = description
  )
}

type_number <- function(
  min = NULL,
  max = NULL,
  required = TRUE,
  description = NULL
) {
  new_type(
    required,
    type = "number",
    minimum = min,
    maximum = max,
    description = description
  )
}

type_boolean <- function(
  required = TRUE,
  description = NULL
) {
  new_type(
    required,
    type = "boolean",
    description = description
  )
}

type_enum <- function(
  values,
  titles = NULL,
  required = TRUE,
  description = NULL,
  enum_names = FALSE
) {
  if (!is.null(titles) && length(titles) != length(values)) {
    stop(
      "`titles` must have one title per value.",
      call. = FALSE
    )
  }
  if (is.null(titles) || enum_names) {
    return(
      new_type(
        required,
        type = "string",
        enum = as.list(
          values
        ),
        enumNames = as.list(
          titles
        ),
        description = description
      )
    )
  }
  new_type(
    required,
    type = "string",
    oneOf = unname(
      Map(
        function(value, title) {
          list(
            const = value,
            title = title
          )
        },
        values,
        titles
      )
    ),
    description = description
  )
}

type_array <- function(
  items,
  min_items = NULL,
  max_items = NULL,
  required = TRUE,
  description = NULL
) {
  schema <- items$schema
  if (!is.null(schema$oneOf)) {
    schema <- Filter(
      length,
      list(
        anyOf = schema$oneOf,
        description = schema$description
      )
    )
  }
  new_type(
    required,
    type = "array",
    items = schema,
    minItems = min_items,
    maxItems = max_items,
    description = description
  )
}

type_object <- function(
  ...,
  .required = TRUE,
  .description = NULL
) {
  fields <- list(
    ...
  )
  new_type(
    .required,
    type = "object",
    properties = lapply(
      fields,
      `[[`,
      "schema"
    ),
    required = as.list(
      names(fields)[vapply(
        fields,
        `[[`,
        logical(1),
        "required"
      )]
    ),
    additionalProperties = FALSE,
    description = .description
  )
}
