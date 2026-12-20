tool_input_schema <- function(
  block,
  fun
) {
  params <- formals(
    block$object$value
  )
  types <- list()
  for (tag in roxygen2::block_get_tags(
    block,
    "mcpType"
  )) {
    if (!tag$val$name %in% names(params)) {
      stop(
        "`",
        fun,
        "`: `@mcpType ",
        tag$val$name,
        "` names no parameter."
      )
    }
    if (!is.null(types[[tag$val$name]])) {
      stop(
        "`",
        fun,
        "`: parameter `",
        tag$val$name,
        "` has two `@mcpType`."
      )
    }
    types[[tag$val$name]] <- param_type(
      tag,
      block,
      fun
    )
  }
  no_default <- missing_defaults(
    params
  )
  for (param in names(params)) {
    if (is.null(types[[param]])) {
      stop(
        "`",
        fun,
        "`: parameter `",
        param,
        "` has no `@mcpType`."
      )
    }
    if (types[[param]]$required != no_default[[param]]) {
      stop(
        "`",
        fun,
        "`: parameter `",
        param,
        "` needs `required = FALSE` if and only if it has a default value."
      )
    }
    default <- default_value(
      params[[param]]
    )
    if (
      !no_default[[param]] &&
        is.atomic(default) &&
        length(default) == 1 &&
        !is.na(default)
    ) {
      problem <- argument_problem(
        default,
        types[[param]]$schema
      )
      if (!is.null(problem)) {
        stop(
          "`",
          fun,
          "`: the default of `",
          param,
          "` does not fit its `@mcpType`: it must ",
          problem,
          "."
        )
      }
    }
  }
  do.call(
    type_object,
    types[names(params)]
  )$schema
}

param_type <- function(
  tag,
  block,
  fun
) {
  type <- tryCatch(
    eval(
      str2lang(
        tag$val$description
      ),
      topenv()
    ),
    error = function(error) {
      stop(
        "`",
        fun,
        "`: `@mcpType ",
        tag$val$name,
        "`: ",
        conditionMessage(
          error
        ),
        call. = FALSE
      )
    }
  )
  if (
    !identical(
      names(type),
      c(
        "schema",
        "required"
      )
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpType ",
      tag$val$name,
      "` is not a mordew type."
    )
  }
  type$schema$description <- param_description(
    block,
    fun,
    tag$val$name
  )
  type
}

header_params <- function(
  block,
  fun,
  schema
) {
  headers <- character()
  for (tag in roxygen2::block_get_tags(
    block,
    "mcpHeader"
  )) {
    param <- tag$val$name
    header <- trimws(
      tag$val$description
    )
    type <- schema$properties[[param]]$type
    if (is.null(type)) {
      stop(
        "`",
        fun,
        "`: `@mcpHeader ",
        param,
        "` names no parameter the model gives."
      )
    }
    if (!type %in% c("string", "integer", "boolean")) {
      stop(
        "`",
        fun,
        "`: `@mcpHeader ",
        param,
        "` needs a string, integer or boolean parameter."
      )
    }
    if (!grepl("^[!#$%&'*+.^_`|~0-9A-Za-z-]+$", header)) {
      stop(
        "`",
        fun,
        "`: `@mcpHeader ",
        param,
        "` needs a header name made of letters, digits and !#$%&'*+-.^_`|~."
      )
    }
    if (tolower(header) %in% tolower(headers)) {
      stop(
        "`",
        fun,
        "`: `@mcpHeader` names `",
        header,
        "` twice, whatever the case."
      )
    }
    headers <- c(
      headers,
      header
    )
    schema$properties[[param]][["x-mcp-header"]] <- header
  }
  schema
}

schema_keywords <- function(
  block,
  fun
) {
  value <- roxygen2::block_get_tag_value(
    block,
    "mcpSchema"
  )
  if (is.null(value)) {
    return(
      NULL
    )
  }
  keywords <- eval(
    str2lang(
      value
    ),
    topenv()
  )
  if (
    !is.list(keywords) ||
      is.null(names(keywords)) ||
      !all(nzchar(names(keywords)))
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpSchema` must be a named list of JSON Schema keywords."
    )
  }
  if (
    any(
      names(keywords) %in%
        c(
          "type",
          "properties",
          "required",
          "additionalProperties"
        )
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpSchema` cannot set type, properties, required or additionalProperties, which the `@mcpType` tags write."
    )
  }
  required_arrays(
    keywords
  )
}

required_arrays <- function(
  schema
) {
  if (!is.list(schema)) {
    return(
      schema
    )
  }
  schema <- lapply(
    schema,
    required_arrays
  )
  if (is.character(schema[["required"]])) {
    schema[["required"]] <- as.list(
      schema[["required"]]
    )
  }
  schema
}

output_schema <- function(
  block,
  fun,
  returns
) {
  output <- roxygen2::block_get_tag_value(
    block,
    "mcpOutput"
  )
  if (is.null(output)) {
    return(
      NULL
    )
  }
  if (returns != "json") {
    stop(
      "`",
      fun,
      "` has an `@mcpOutput`: it needs `@mcpReturns json`."
    )
  }
  type <- eval(
    str2lang(
      output
    ),
    topenv()
  )
  if (!is.list(type) || !identical(type$schema$type, "object")) {
    stop(
      "`",
      fun,
      "`: `@mcpOutput` must be a type_object()."
    )
  }
  type$schema
}

model_schema <- function(
  schema,
  asked
) {
  if (length(asked) == 0) {
    return(
      schema
    )
  }
  schema$properties[asked] <- NULL
  schema$required <- as.list(
    setdiff(
      unlist(
        schema$required
      ),
      asked
    )
  )
  schema
}
