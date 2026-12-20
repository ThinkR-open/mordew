app_mime_type <- "text/html;profile=mcp-app"

ui_declared <- function(
  client
) {
  extensions <- client[["extensions"]]
  ui <- if (is.list(extensions)) {
    extensions[["io.modelcontextprotocol/ui"]]
  }
  is.list(ui) && app_mime_type %in% unlist(ui[["mimeTypes"]])
}

visible_tools <- function(
  registry,
  client
) {
  if (
    ui_declared(
      client
    )
  ) {
    return(
      registry
    )
  }
  Filter(
    function(entry) {
      visibility <- entry$tool[["_meta"]]$ui$visibility
      is.null(visibility) || "model" %in% visibility
    },
    registry
  )
}

page_meta <- function(
  block,
  fun,
  uri
) {
  ui <- Filter(
    Negate(
      is.null
    ),
    list(
      csp = page_csp(
        block,
        fun
      ),
      permissions = page_permissions(
        block,
        fun
      ),
      domain = page_domain(
        block,
        fun
      ),
      prefersBorder = page_border(
        block,
        fun
      )
    )
  )
  if (length(ui) == 0) {
    return(
      NULL
    )
  }
  if (
    !startsWith(
      uri,
      "ui://"
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpCsp`, `@mcpPermission`, `@mcpDomain` and `@mcpBorder` are for the page of an MCP App, with a `ui://` URI."
    )
  }
  list(
    ui = ui
  )
}

page_csp <- function(
  block,
  fun
) {
  csp <- NULL
  for (tag in roxygen2::block_get_tags(
    block,
    "mcpCsp"
  )) {
    words <- strsplit(
      tag$val,
      "[[:space:]]+"
    )[[1]]
    if (
      length(words) < 2 ||
        !words[[1]] %in% c("connect", "resource", "frame", "baseUri")
    ) {
      stop(
        "`",
        fun,
        "`: `@mcpCsp` takes connect, resource, frame or baseUri, then one domain or more."
      )
    }
    wrong <- grep(
      "^[a-z][a-z0-9+.-]*://[^/;,'\"]+$",
      words[-1],
      invert = TRUE,
      value = TRUE
    )
    if (length(wrong) > 0) {
      stop(
        "`",
        fun,
        "`: `@mcpCsp` takes origins, such as `https://cdn.example.com`, not `",
        wrong[[1]],
        "`."
      )
    }
    field <- paste0(
      words[[1]],
      "Domains"
    )
    csp[[field]] <- c(
      csp[[field]],
      as.list(
        words[-1]
      )
    )
  }
  csp
}

page_domain <- function(
  block,
  fun
) {
  domain <- roxygen2::block_get_tag_value(
    block,
    "mcpDomain"
  )
  if (!is.null(domain) && grepl("[[:space:]]", domain)) {
    stop(
      "`",
      fun,
      "`: `@mcpDomain` takes one domain, not `",
      domain,
      "`."
    )
  }
  domain
}

page_permissions <- function(
  block,
  fun
) {
  permissions <- roxygen2::block_get_tag_value(
    block,
    "mcpPermission"
  )
  if (is.null(permissions)) {
    return(
      NULL
    )
  }
  asked <- strsplit(
    permissions,
    "[[:space:]]+"
  )[[1]]
  if (
    !all(
      asked %in% c("camera", "microphone", "geolocation", "clipboardWrite")
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@mcpPermission` takes camera, microphone, geolocation or clipboardWrite."
    )
  }
  if (anyDuplicated(asked) > 0) {
    stop(
      "`",
      fun,
      "`: `@mcpPermission` names `",
      asked[duplicated(asked)][[1]],
      "` twice."
    )
  }
  stats::setNames(
    rep(
      list(
        empty_object()
      ),
      length(asked)
    ),
    asked
  )
}

page_border <- function(
  block,
  fun
) {
  border <- roxygen2::block_get_tag_value(
    block,
    "mcpBorder"
  )
  if (is.null(border)) {
    return(
      NULL
    )
  }
  if (!border %in% c("true", "false")) {
    stop(
      "`",
      fun,
      "`: `@mcpBorder` takes true or false."
    )
  }
  border == "true"
}

tool_widget <- function(
  block,
  fun,
  tool
) {
  widget <- roxygen2::block_get_tag_value(
    block,
    "mcpWidget"
  )
  if (!is.null(widget) && is.null(tool[["_meta"]]$ui$resourceUri)) {
    stop(
      "`",
      fun,
      "`: `@mcpWidget` needs `@mcpApp`, the page that shows the widget."
    )
  }
  if (!is.null(widget)) {
    check_function(
      block,
      fun,
      "mcpWidget",
      widget
    )
  }
  widget
}
