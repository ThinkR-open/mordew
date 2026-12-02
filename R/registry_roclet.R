#' Roclet generating the tool registry
#'
#' Turns the `@mcpTool` functions of a package into its tool registry,
#' `mordew_registry`, its `@mcpResource` functions into
#' `mordew_resources`, and its `@mcpPrompt` functions into
#' `mordew_prompts`.
#' Enable it in the package's `DESCRIPTION` with
#' `Roxygen: list(roclets = c("collate", "namespace", "rd", "mordew::registry_roclet"))`.
#'
#' @return A roclet, to name in the `Roxygen` field of `DESCRIPTION`.
#' @examples
#' # In the DESCRIPTION of a package made by create_mordew():
#' # Roxygen: list(markdown = TRUE, roclets = c("collate", "namespace", "rd",
#' #   "mordew::registry_roclet"))
#' class(
#'   registry_roclet()
#' )
#' @export
registry_roclet <- function() {
  roxygen2::roclet(
    "registry"
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpTool <- function(
  x
) {
  x$val <- trimws(
    x$raw
  )
  x
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpResource <- function(
  x
) {
  roxygen2::tag_value(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpApp <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpVisibility <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpCsp <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpPermission <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpDomain <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpBorder <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpWidget <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpReturns <- function(
  x
) {
  roxygen2::tag_name(
    x
  )
}

parse_toggle <- function(
  x
) {
  roxygen2::tag_toggle(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpPrompt <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpReadOnly <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpNonDestructive <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpIdempotent <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpClosedWorld <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpLimit <- function(
  x
) {
  roxygen2::tag_words(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpTask <- function(
  x
) {
  roxygen2::tag_value(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpIcon <- function(
  x
) {
  roxygen2::tag_words(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpOutput <- function(
  x
) {
  roxygen2::tag_value(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpComplete <- function(
  x
) {
  roxygen2::tag_words(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpElicit <- function(
  x
) {
  roxygen2::tag_name(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpConfirm <- function(
  x
) {
  roxygen2::tag_value(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpSample <- function(
  x
) {
  roxygen2::tag_two_part(
    x,
    "a parameter",
    "a message",
    markdown = FALSE
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpHeader <- function(
  x
) {
  roxygen2::tag_two_part(
    x,
    "a parameter",
    "a header name",
    markdown = FALSE
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpSchema <- function(
  x
) {
  roxygen2::tag_value(
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpType <- function(
  x
) {
  roxygen2::tag_two_part(
    x,
    "a parameter",
    "a type",
    markdown = FALSE
  )
}

#' @exportS3Method roxygen2::roclet_process
roclet_process.roclet_registry <- function(
  x,
  blocks,
  env,
  base_path
) {
  registry <- list()
  resources <- list()
  prompts <- list()
  server_icons <- NULL
  functions <- character()
  for (block in blocks) {
    if (identical(block$call, "_PACKAGE")) {
      server_icons <- icons(
        block,
        "The package"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        "mcpTool"
      )
    ) {
      entry <- tool_entry(
        block
      )
      registry <- add_entry(
        registry,
        entry$tool$name,
        entry,
        "Two tools are named"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        "mcpResource"
      )
    ) {
      entry <- resource_entry(
        block
      )
      resources <- add_entry(
        resources,
        entry$resource$uri,
        entry,
        "Two resources have the URI"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        "mcpPrompt"
      )
    ) {
      entry <- prompt_entry(
        block
      )
      prompts <- add_entry(
        prompts,
        entry$prompt$name,
        entry,
        "Two prompts are named"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        c(
          "mcpTool",
          "mcpResource",
          "mcpPrompt"
        )
      )
    ) {
      functions <- add_function(
        functions,
        block$object$alias
      )
    }
  }
  check_app_pages(
    registry,
    resources
  )
  list(
    tools = registry,
    resources = resources,
    prompts = prompts,
    icons = server_icons
  )
}

check_app_pages <- function(
  tools,
  resources
) {
  for (entry in tools) {
    page <- entry$tool[["_meta"]]$ui$resourceUri
    if (!is.null(page) && !page %in% names(resources)) {
      stop(
        "`",
        entry$tool$name,
        "`: the page `",
        page,
        "` of `@mcpApp` is not a resource of the server."
      )
    }
  }
}

add_function <- function(
  functions,
  fun
) {
  if (fun %in% functions) {
    stop(
      "Two functions are named `",
      fun,
      "`: a tool, a resource and a prompt each need their own function."
    )
  }
  c(
    functions,
    fun
  )
}

add_entry <- function(
  entries,
  key,
  entry,
  duplicate
) {
  if (key %in% names(entries)) {
    stop(
      duplicate,
      " `",
      key,
      "`."
    )
  }
  entries[[key]] <- entry
  entries
}

resource_entry <- function(
  block
) {
  fun <- block_fun(
    block,
    "resource"
  )
  returns <- roxygen2::block_get_tag_value(
    block,
    "mcpReturns"
  )
  if (is.null(returns)) {
    returns <- "text"
  }
  check_returns(
    returns,
    fun,
    c(
      "text",
      "table",
      "image",
      "json",
      "html"
    )
  )
  uri <- roxygen2::block_get_tag_value(
    block,
    "mcpResource"
  )
  if (
    !valid_format(
      uri,
      "uri"
    )
  ) {
    stop(
      "`",
      fun,
      "`: `",
      uri,
      "` is not a URI: it needs a scheme, as in `runlog://surfaces`."
    )
  }
  if (
    startsWith(
      uri,
      "ui://"
    ) !=
      (returns == "html")
  ) {
    stop(
      "`",
      fun,
      "`: a `ui://` URI and `@mcpReturns html` go together, for the page of an MCP App."
    )
  }
  variables <- uri_variables(
    uri
  )
  check_variables(
    uri,
    variables,
    fun,
    names(
      formals(
        block$object$value
      )
    )
  )
  resource <- list(
    uri = uri,
    name = fun,
    title = required_tag(
      block,
      fun,
      "title",
      "clients show it to users."
    ),
    description = required_tag(
      block,
      fun,
      "description",
      "clients use it to tell the model what the resource holds."
    ),
    mimeType = c(
      text = "text/plain",
      table = "text/markdown",
      image = "image/png",
      json = "application/json",
      html = app_mime_type
    )[[returns]]
  )
  if (length(variables) > 0) {
    names(resource)[[1]] <- "uriTemplate"
  }
  resource$icons <- icons(
    block,
    fun
  )
  resource[["_meta"]] <- page_meta(
    block,
    fun,
    uri
  )
  entry <- list(
    fun = fun,
    resource = resource,
    returns = returns
  )
  entry$complete <- completions(
    block,
    fun,
    variables
  )
  entry
}

completions <- function(
  block,
  fun,
  names
) {
  complete <- list()
  for (tag in roxygen2::block_get_tags(
    block,
    "mcpComplete"
  )) {
    if (length(tag$val) != 2) {
      stop(
        "`",
        fun,
        "` needs `@mcpComplete <argument> <function>`."
      )
    }
    if (!tag$val[[1]] %in% names) {
      stop(
        "`",
        fun,
        "`: `@mcpComplete ",
        tag$val[[1]],
        "` names no argument."
      )
    }
    complete[[tag$val[[1]]]] <- tag$val[[2]]
  }
  if (length(complete) > 0) {
    complete
  }
}

uri_variables <- function(
  uri
) {
  regmatches(
    uri,
    gregexpr(
      "(?<=\\{)[^{}]*(?=\\})",
      uri,
      perl = TRUE
    )
  )[[1]]
}

check_variables <- function(
  uri,
  variables,
  fun,
  args
) {
  wrong <- variables[
    !grepl(
      "^[A-Za-z][A-Za-z0-9_]*$",
      variables
    )
  ]
  if (length(wrong) > 0) {
    stop(
      "`",
      uri,
      "`: `{",
      wrong[[1]],
      "}` is not supported, only `{name}` variables are."
    )
  }
  if (
    !setequal(
      variables,
      args
    )
  ) {
    stop(
      "The arguments of `",
      fun,
      "` must be the variables of `",
      uri,
      "`."
    )
  }
}

check_returns <- function(
  returns,
  fun,
  kinds = c(
    "text",
    "table",
    "image",
    "json",
    "content"
  )
) {
  if (
    !isTRUE(
      returns %in% kinds
    )
  ) {
    stop(
      "`",
      fun,
      "` needs `@mcpReturns` ",
      paste(
        utils::head(
          kinds,
          -1
        ),
        collapse = ", "
      ),
      " or ",
      utils::tail(
        kinds,
        1
      ),
      "."
    )
  }
}

prompt_entry <- function(
  block
) {
  fun <- block_fun(
    block,
    "prompt"
  )
  params <- formals(
    block$object$value
  )
  entry <- list(
    fun = fun,
    prompt = list(
      name = fun,
      title = required_tag(
        block,
        fun,
        "title",
        "clients show it to users."
      ),
      description = required_tag(
        block,
        fun,
        "description",
        "clients show it to users to pick the prompt."
      ),
      arguments = unname(
        Map(
          function(param, required) {
            list(
              name = param,
              description = param_description(
                block,
                fun,
                param
              ),
              required = required
            )
          },
          names(
            params
          ),
          missing_defaults(
            params
          )
        )
      )
    )
  )
  entry$prompt$icons <- icons(
    block,
    fun
  )
  entry$complete <- completions(
    block,
    fun,
    names(
      params
    )
  )
  entry
}

missing_defaults <- function(
  params
) {
  vapply(
    params,
    identical,
    logical(1),
    quote(
      expr =
    )
  )
}

required_tag <- function(
  block,
  fun,
  tag,
  reason
) {
  value <- roxygen2::block_get_tag(
    block,
    tag
  )$raw
  if (is.null(value)) {
    stop(
      "`",
      fun,
      "` has no ",
      tag,
      ": ",
      reason
    )
  }
  value
}

block_fun <- function(
  block,
  kind
) {
  fun <- block$object$alias
  if (
    !is.function(
      block$object$value
    )
  ) {
    stop(
      "`",
      fun,
      "` is not a function: only a function can be a ",
      kind,
      "."
    )
  }
  fun
}

tool_entry <- function(
  block
) {
  fun <- block_fun(
    block,
    "tool"
  )
  name <- roxygen2::block_get_tag_value(
    block,
    "mcpTool"
  )
  if (name == "") {
    name <- fun
  }
  if (
    !grepl(
      "^[A-Za-z0-9_.-]{1,128}$",
      name
    )
  ) {
    stop(
      "`",
      name,
      "` is not a valid tool name: use 1 to 128 characters among A-Z a-z 0-9 _ - ."
    )
  }
  title <- required_tag(
    block,
    fun,
    "title",
    "clients show it to users."
  )
  description <- required_tag(
    block,
    fun,
    "description",
    "the model reads it to choose the tool."
  )
  returns <- roxygen2::block_get_tag_value(
    block,
    "mcpReturns"
  )
  check_returns(
    returns,
    fun
  )
  schema <- tool_input_schema(
    block,
    fun
  )
  elicit <- tool_sampling(
    block,
    fun,
    schema
  )
  if (is.null(elicit)) {
    elicit <- tool_elicitation(
      block,
      fun,
      schema
    )
  }
  tool <- list(
    name = name,
    title = title,
    description = description,
    inputSchema = c(
      model_schema(
        schema,
        names(
          elicit$requestedSchema$properties
        )
      ),
      schema_keywords(
        block,
        fun
      )
    )
  )
  tool$inputSchema <- header_params(
    block,
    fun,
    tool$inputSchema
  )
  tool$icons <- icons(
    block,
    fun
  )
  tool$execution <- tool_execution(
    block,
    fun
  )
  tool$outputSchema <- output_schema(
    block,
    fun,
    returns
  )
  tool$annotations <- tool_annotations(
    block
  )
  tool[["_meta"]] <- tool_app(
    block,
    fun
  )
  entry <- list(
    fun = fun,
    tool = tool,
    returns = returns
  )
  entry$limit <- tool_limit(
    block,
    fun,
    returns
  )
  entry$elicit <- elicit
  entry$widget <- tool_widget(
    block,
    fun,
    tool
  )
  entry
}

tool_app <- function(
  block,
  fun
) {
  ui <- list()
  page <- roxygen2::block_get_tag_value(
    block,
    "mcpApp"
  )
  if (!is.null(page)) {
    if (
      !startsWith(
        page,
        "ui://"
      )
    ) {
      stop(
        "`",
        fun,
        "`: `@mcpApp` takes the `ui://` URI of a page."
      )
    }
    ui$resourceUri <- page
  }
  visibility <- roxygen2::block_get_tag_value(
    block,
    "mcpVisibility"
  )
  if (!is.null(visibility)) {
    callers <- strsplit(
      visibility,
      "[[:space:]]+"
    )[[1]]
    if (!all(callers %in% c("model", "app"))) {
      stop(
        "`",
        fun,
        "`: `@mcpVisibility` takes `model`, `app` or both."
      )
    }
    ui$visibility <- as.list(
      unique(
        callers
      )
    )
  }
  if (length(ui) > 0) {
    list(
      ui = ui
    )
  }
}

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
  properties <- schema$properties[asked]
  defaults <- formals(
    block$object$value
  )[asked]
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

is_form_type <- function(
  property
) {
  choices <- identical(property$type, "array") &&
    !is.null(c(property$items$enum, property$items$anyOf))
  property$type %in% c("string", "number", "integer", "boolean") || choices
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

placeholders <- function(
  text
) {
  sub(
    "^[{](.*)[}]$",
    "\\1",
    regmatches(
      text,
      gregexpr(
        "[{][A-Za-z0-9._]+[}]",
        text
      )
    )[[1]]
  )
}

tool_execution <- function(
  block,
  fun
) {
  support <- roxygen2::block_get_tag_value(
    block,
    "mcpTask"
  )
  if (is.null(support)) {
    return(
      NULL
    )
  }
  if (!support %in% c("optional", "required")) {
    stop(
      "`",
      fun,
      "` needs `@mcpTask optional` or `@mcpTask required`."
    )
  }
  list(
    taskSupport = support
  )
}

icons <- function(
  block,
  fun
) {
  tags <- roxygen2::block_get_tags(
    block,
    "mcpIcon"
  )
  if (length(tags) > 0) {
    lapply(
      tags,
      function(tag) {
        icon(
          tag$val,
          fun
        )
      }
    )
  }
}

icon <- function(
  words,
  fun
) {
  if (!grepl("^(https?|data):", words[[1]])) {
    stop(
      "`",
      fun,
      "`: an icon needs an http, https or data URI, not `",
      words[[1]],
      "`."
    )
  }
  result <- list(
    src = words[[1]]
  )
  for (option in words[-1]) {
    key <- sub(
      "=.*",
      "",
      option
    )
    if (
      !grepl("=", option, fixed = TRUE) ||
        !key %in%
          c(
            "mimeType",
            "sizes",
            "theme"
          )
    ) {
      stop(
        "`",
        fun,
        "`: `@mcpIcon` takes mimeType=, sizes= and theme=, not `",
        option,
        "`."
      )
    }
    value <- sub(
      "^[^=]*=",
      "",
      option
    )
    result[[key]] <- switch(
      key,
      mimeType = value,
      sizes = icon_sizes(
        value,
        fun
      ),
      theme = icon_theme(
        value,
        fun
      )
    )
  }
  result
}

icon_sizes <- function(
  value,
  fun
) {
  sizes <- strsplit(
    value,
    ",",
    fixed = TRUE
  )[[1]]
  wrong <- sizes[!grepl("^([0-9]+x[0-9]+|any)$", sizes)]
  if (length(wrong) > 0) {
    stop(
      "`",
      fun,
      "`: icon sizes are WxH or any, not `",
      wrong[[1]],
      "`."
    )
  }
  as.list(
    sizes
  )
}

icon_theme <- function(
  value,
  fun
) {
  if (!value %in% c("light", "dark")) {
    stop(
      "`",
      fun,
      "`: an icon theme is light or dark, not `",
      value,
      "`."
    )
  }
  value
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
  keywords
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

tool_limit <- function(
  block,
  fun,
  returns
) {
  words <- roxygen2::block_get_tag_value(
    block,
    "mcpLimit"
  )
  if (is.null(words)) {
    return(
      NULL
    )
  }
  if (
    length(words) != 2 ||
      words[[1]] != "rows" ||
      !grepl(
        "^[1-9][0-9]*$",
        words[[2]]
      )
  ) {
    stop(
      "`",
      fun,
      "` needs `@mcpLimit rows <n>`, with n a positive integer."
    )
  }
  if (returns != "table") {
    stop(
      "`",
      fun,
      "` returns ",
      returns,
      ": `@mcpLimit rows` needs `@mcpReturns table`."
    )
  }
  list(
    rows = as.integer(
      words[[2]]
    )
  )
}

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
    if (
      !no_default[[param]] &&
        is.atomic(params[[param]]) &&
        length(params[[param]]) == 1 &&
        !is.na(params[[param]])
    ) {
      problem <- argument_problem(
        params[[param]],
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

param_description <- function(
  block,
  fun,
  param
) {
  for (tag in roxygen2::block_get_tags(
    block,
    "param"
  )) {
    if (tag$val$name == param) {
      return(
        trimws(
          sub(
            "^\\S+\\s+",
            "",
            tag$raw
          )
        )
      )
    }
  }
  stop(
    "`",
    fun,
    "`: parameter `",
    param,
    "` has no `@param`."
  )
}

tool_annotations <- function(
  block
) {
  hints <- list(
    mcpReadOnly = list(
      readOnlyHint = TRUE
    ),
    mcpNonDestructive = list(
      destructiveHint = FALSE
    ),
    mcpIdempotent = list(
      idempotentHint = TRUE
    ),
    mcpClosedWorld = list(
      openWorldHint = FALSE
    )
  )
  unlist(
    unname(
      hints[
        vapply(
          names(hints),
          roxygen2::block_has_tags,
          logical(1),
          block = block
        )
      ]
    ),
    recursive = FALSE
  )
}

#' @exportS3Method roxygen2::roclet_output
roclet_output.roclet_registry <- function(
  x,
  results,
  base_path,
  ...
) {
  writeLines(
    c(
      "# Generated by mordew: do not edit by hand.",
      "",
      assignment(
        "mordew_registry",
        results$tools
      ),
      "",
      assignment(
        "mordew_resources",
        results$resources
      ),
      "",
      assignment(
        "mordew_prompts",
        results$prompts
      ),
      if (!is.null(results$icons)) {
        c(
          "",
          assignment(
            "mordew_icons",
            results$icons
          )
        )
      }
    ),
    file.path(
      base_path,
      "R",
      "mordew_registry.R"
    )
  )
}

assignment <- function(
  name,
  value
) {
  paste(
    name,
    "<-",
    ascii_code(
      as_code(
        value
      )
    )
  )
}

ascii_code <- function(
  code
) {
  points <- utf8ToInt(
    code
  )
  chars <- intToUtf8(
    points,
    multiple = TRUE
  )
  chars[points > 127] <- sprintf(
    "\\U{%x}",
    points[points > 127]
  )
  paste(
    chars,
    collapse = ""
  )
}

as_code <- function(
  x,
  indent = ""
) {
  if (!is.list(x)) {
    return(
      deparse(
        x
      )
    )
  }
  if (length(x) == 0) {
    return(
      if (is.null(names(x))) {
        "list()"
      } else {
        "structure(list(), names = character())"
      }
    )
  }
  inner <- paste0(
    indent,
    "  "
  )
  keys <- if (!is.null(names(x))) {
    paste0(
      vapply(
        lapply(
          names(x),
          as.name
        ),
        deparse,
        "",
        backtick = TRUE
      ),
      " = "
    )
  }
  paste0(
    "list(\n",
    paste0(
      inner,
      keys,
      vapply(
        x,
        as_code,
        "",
        indent = inner
      ),
      collapse = ",\n"
    ),
    "\n",
    indent,
    ")"
  )
}
