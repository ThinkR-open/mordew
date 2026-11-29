nano_request <- function(
  body = '{"jsonrpc":"2.0","id":1,"method":"ping"}',
  method = "POST",
  headers = c(
    "Content-Type" = "application/json"
  ),
  uri = "/mcp"
) {
  list(
    method = method,
    uri = uri,
    headers = headers,
    body = charToRaw(
      body
    )
  )
}

fake_conn <- function() {
  conn <- new.env()
  conn$status <- 200L
  conn$headers <- list()
  conn$sent <- character()
  conn$closed <- FALSE
  conn$set_status <- function(code) {
    conn$status <- code
  }
  conn$set_header <- function(name, value) {
    conn$headers[[name]] <- value
  }
  conn$send <- function(data) {
    conn$sent <- c(
      conn$sent,
      data
    )
  }
  conn$close <- function() {
    conn$closed <- TRUE
  }
  conn
}

http_request <- function(
  body = '{"jsonrpc":"2.0","id":1,"method":"ping"}',
  method = "POST",
  headers = list(),
  path = "/mcp"
) {
  list(
    method = method,
    path = path,
    headers = headers,
    body = body
  )
}

free_port <- function() {
  socket <- nanonext::socket(
    listen = "tcp://127.0.0.1:0"
  )
  on.exit(
    close(
      socket
    )
  )
  nanonext::opt(
    socket$listener[[1]],
    "tcp-bound-port"
  )
}

initialize_body <- '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{"elicitation":{}},"clientInfo":{"name":"test","version":"1"}}}'

open_session <- function(
  front
) {
  handle_http(
    http_request(
      initialize_body
    ),
    front
  )$headers[["MCP-Session-Id"]]
}

modern_headers <- function(
  method,
  name = NULL
) {
  c(
    list(
      "mcp-protocol-version" = "2026-07-28",
      "mcp-method" = method
    ),
    if (!is.null(name)) {
      list(
        "mcp-name" = name
      )
    }
  )
}
