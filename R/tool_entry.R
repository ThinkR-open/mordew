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
    if (grepl("[[:space:]]", page)) {
      stop(
        "`",
        fun,
        "`: `@mcpApp` takes the `ui://` URI of one page, not `",
        page,
        "`."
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
      ) ||
      as.numeric(words[[2]]) > .Machine$integer.max
  ) {
    stop(
      "`",
      fun,
      "` needs `@mcpLimit rows <n>`, with n a positive integer up to ",
      .Machine$integer.max,
      "."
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
