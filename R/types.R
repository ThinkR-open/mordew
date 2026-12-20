check_bounds <- function(
  bounds,
  count = FALSE,
  whole = count
) {
  for (name in names(bounds)) {
    bound <- bounds[[name]]
    if (
      !is.null(bound) &&
        !isTRUE(
          is.numeric(bound) &&
            length(bound) == 1 &&
            is.finite(bound) &&
            (!whole || bound %% 1 == 0) &&
            (!count || bound >= 0)
        )
    ) {
      stop(
        "`",
        name,
        "` must be ",
        if (count) {
          "a whole number, 0 or more"
        } else if (whole) {
          "a whole number"
        } else {
          "a number"
        },
        ".",
        call. = FALSE
      )
    }
  }
  if (isTRUE(bounds[[1]] > bounds[[2]])) {
    stop(
      "`",
      names(bounds)[[1]],
      "` must not be above `",
      names(bounds)[[2]],
      "`.",
      call. = FALSE
    )
  }
}

new_type <- function(
  .required,
  ...
) {
  if (!isTRUE(.required) && !isFALSE(.required)) {
    stop(
      "`required` must be TRUE or FALSE.",
      call. = FALSE
    )
  }
  description <- list(
    ...
  )$description
  if (!is.null(description) && !is_string(description)) {
    stop(
      "`description` must be a string or NULL.",
      call. = FALSE
    )
  }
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

#' Types of parameters, fields and results
#'
#' Describe the JSON schema of a value: a parameter of a tool in
#' `@mcpType`, the structured result of a tool in `@mcpOutput`, or a field
#' of a form in [input_form()]. Forms take strings, numbers, integers,
#' booleans and choices, single or as an array.
#'
#' @param pattern A regular expression the string must match, which must
#'   compile as a Perl-compatible expression.
#' @param format `"email"`, `"uri"`, `"date"` or `"date-time"`.
#' @param min_length,max_length Bounds on the number of characters.
#' @param min,max Bounds on the value: finite numbers, whole ones for an
#'   integer.
#' @param required Whether the value must be given.
#' @param description The description of the value, for the model or the
#'   user.
#' @param values The values to choose from: distinct strings, without
#'   `NA`.
#' @param titles The titles shown for the values, one per value.
#' @param enum_names Whether to write the titles in the deprecated
#'   `enumNames` rather than `oneOf`, for the clients that read only it.
#' @param items The type of each item.
#' @param min_items,max_items Bounds on the number of items.
#' @param ... The fields of the object, named, made by the `type_*()`
#'   functions.
#' @param .required,.description `required` and `description` of the
#'   object.
#'
#' @return A type: a list with the `schema` and whether it is `required`.
#' @examples
#' type_string(
#'   max_length = 80
#' )$schema
#' type_object(
#'   year = type_integer(
#'     min = 2015
#'   ),
#'   type = type_enum(
#'     c(
#'       "long",
#'       "interval"
#'     ),
#'     required = FALSE
#'   )
#' )$schema
#' @name types
NULL

#' @rdname types
#' @export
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
  if (!is.null(format) && !isTRUE(format %in% formats)) {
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
  check_bounds(
    list(
      min_length = min_length,
      max_length = max_length
    ),
    count = TRUE
  )
  check_pattern(
    pattern
  )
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

check_pattern <- function(
  pattern
) {
  compiles <- is.null(pattern) ||
    (is_string(pattern) &&
      tryCatch(
        is.logical(
          grepl(
            pattern,
            "",
            perl = TRUE
          )
        ),
        condition = function(condition) {
          FALSE
        }
      ))
  if (!compiles) {
    stop(
      "`pattern` must be a regular expression that compiles.",
      call. = FALSE
    )
  }
}

#' @rdname types
#' @export
type_integer <- function(
  min = NULL,
  max = NULL,
  required = TRUE,
  description = NULL
) {
  check_bounds(
    list(
      min = min,
      max = max
    ),
    whole = TRUE
  )
  new_type(
    required,
    type = "integer",
    minimum = min,
    maximum = max,
    description = description
  )
}

#' @rdname types
#' @export
type_number <- function(
  min = NULL,
  max = NULL,
  required = TRUE,
  description = NULL
) {
  check_bounds(
    list(
      min = min,
      max = max
    )
  )
  new_type(
    required,
    type = "number",
    minimum = min,
    maximum = max,
    description = description
  )
}

#' @rdname types
#' @export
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

#' @rdname types
#' @export
type_enum <- function(
  values,
  titles = NULL,
  required = TRUE,
  description = NULL,
  enum_names = FALSE
) {
  if (length(values) == 0) {
    stop(
      "`values` must have at least one value.",
      call. = FALSE
    )
  }
  if (!is.character(values) || anyNA(values) || anyDuplicated(values) > 0) {
    stop(
      "`values` must be distinct strings, without NA.",
      call. = FALSE
    )
  }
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

#' @rdname types
#' @export
type_array <- function(
  items,
  min_items = NULL,
  max_items = NULL,
  required = TRUE,
  description = NULL
) {
  check_bounds(
    list(
      min_items = min_items,
      max_items = max_items
    ),
    count = TRUE
  )
  check_types(
    list(
      items = items
    )
  )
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

#' @rdname types
#' @export
type_object <- function(
  ...,
  .required = TRUE,
  .description = NULL
) {
  fields <- list(
    ...
  )
  if (sum(nzchar(names(fields))) < length(fields)) {
    stop(
      "Every field of `type_object()` needs a name.",
      call. = FALSE
    )
  }
  check_types(
    fields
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

check_types <- function(
  types
) {
  for (name in names(types)) {
    type <- types[[name]]
    if (!(is.list(type) && is.list(type$schema) && is.logical(type$required))) {
      stop(
        "`",
        name,
        "` must be a type made by the `type_*()` functions.",
        call. = FALSE
      )
    }
  }
}

is_form_type <- function(
  property
) {
  choices <- identical(property$type, "array") &&
    !is.null(c(property$items$enum, property$items$anyOf))
  property$type %in% c("string", "number", "integer", "boolean") || choices
}
