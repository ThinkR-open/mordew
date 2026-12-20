tool_elicitation <- function(
  block,
  fun,
  schema
) {
  asked <- vapply(
    roxygen2::block_get_tags(
      block,
      "mcpElicit"
    ),
    `[[`,
    "",
    "val"
  )
  message <- roxygen2::block_get_tag_value(
    block,
    "mcpConfirm"
  )
  if (is.null(message)) {
    if (length(asked) > 0) {
      stop(
        "`",
        fun,
        "`: `@mcpElicit` needs `@mcpConfirm` to tell the user why the tool asks."
      )
    }
    return(
      NULL
    )
  }
  if (anyDuplicated(asked) > 0) {
    stop(
      "`",
      fun,
      "`: `@mcpElicit ",
      asked[duplicated(asked)][[1]],
      "` is given twice."
    )
  }
  for (name in asked) {
    check_form_field(
      schema$properties[[name]],
      fun,
      name
    )
  }
  check_quoted(
    message,
    schema,
    asked,
    fun,
    "@mcpConfirm"
  )
  properties <- as_object(
    schema$properties[asked]
  )
  defaults <- lapply(
    formals(
      block$object$value
    )[asked],
    default_value
  )
  for (name in asked) {
    if (
      is.atomic(defaults[[name]]) &&
        length(defaults[[name]]) == 1 &&
        !is.na(defaults[[name]]) &&
        !is.infinite(defaults[[name]])
    ) {
      properties[[name]]$default <- defaults[[name]]
    }
  }
  list(
    message = message,
    requestedSchema = list(
      type = "object",
      properties = properties,
      required = as.list(
        intersect(
          unlist(
            schema$required
          ),
          asked
        )
      )
    )
  )
}

tool_sampling <- function(
  block,
  fun,
  schema
) {
  sample <- roxygen2::block_get_tag_value(
    block,
    "mcpSample"
  )
  if (is.null(sample)) {
    return(
      NULL
    )
  }
  if (
    !identical(
      schema$properties[[sample$name]]$type,
      "string"
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpSample ",
      sample$name,
      "` needs a string parameter, which gets the text of the model."
    )
  }
  if (
    length(
      roxygen2::block_get_tags(
        block,
        c(
          "mcpConfirm",
          "mcpElicit"
        )
      )
    ) >
      0
  ) {
    stop(
      "`",
      fun,
      "`: a tool asks the model with `@mcpSample` or the user with `@mcpConfirm`, not both."
    )
  }
  check_quoted(
    sample$description,
    schema,
    sample$name,
    fun,
    "@mcpSample"
  )
  list(
    message = sample$description,
    requestedSchema = list(
      type = "object",
      properties = schema$properties[sample$name],
      required = list(
        sample$name
      )
    ),
    method = "sampling/createMessage"
  )
}

check_quoted <- function(
  message,
  schema,
  asked,
  fun,
  tag
) {
  quoted <- setdiff(
    placeholders(
      message
    ),
    setdiff(
      names(schema$properties),
      asked
    )
  )
  if (length(quoted) > 0) {
    stop(
      "`",
      fun,
      "`: `",
      tag,
      "` quotes `{",
      quoted[[1]],
      "}`, which is not a parameter the model gives."
    )
  }
}

check_form_field <- function(
  property,
  fun,
  name
) {
  if (is.null(property)) {
    stop(
      "`",
      fun,
      "`: `@mcpElicit ",
      name,
      "` names no parameter."
    )
  }
  if (
    !is_form_type(
      property
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpElicit ",
      name,
      "` needs a string, number, integer, boolean or choices type, the only ones MCP forms take."
    )
  }
}
