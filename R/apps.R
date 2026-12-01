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
