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
  entry$limit <- tool_limit(
    block,
    fun,
    returns
  )
  entry$complete <- completions(
    block,
    fun,
    variables
  )
  entry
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
  if (anyDuplicated(variables) > 0) {
    stop(
      "`",
      uri,
      "`: `{",
      variables[duplicated(variables)][[1]],
      "}` comes twice."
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
