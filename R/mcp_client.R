#' Talk to an MCP server over stdio
#'
#' `mcp_client()` starts an MCP server as a child process, as a client
#' application does, and opens an MCP 2025-11-25 session with it over
#' stdio. `mcp_request()` sends it a request and returns the result, or a
#' notification, for a method that starts with `notifications/`, without an
#' id; `mcp_close()` closes the session and stops the server, with the
#' processes it started, as through `sh -c`, `npx` or `docker run`. The
#' client speaks MCP 2025-11-25 only: the 2026-07-28 requests are tested by
#' [expect_conformance()]. The server can be
#' written in any language. The client answers the questions of the server
#' with `answer`, `sample` and `roots`, as [call_tool()] does, declares
#' only the capabilities it got an answer for, and answers -32601 to a
#' request for another. `mcp_close()` closes the input of the server,
#' waits `timeout` seconds for it to stop, then asks it to terminate, and
#' kills it a second later.
#'
#' @param command The command that starts the server.
#' @param args Its arguments.
#' @param timeout Seconds to wait for each answer of the server. A request
#'   that gets none is cancelled with `notifications/cancelled`.
#' @inheritParams call_tool
#' @param client A client made by `mcp_client()`.
#' @param method The method of the request, such as `"tools/call"`.
#' @param params The parameters of the request, a named list.
#'
#' @return `mcp_client()`: the client. `mcp_request()`: the result of the
#'   request, a list; an error of the server stops with its message.
#'   `mcp_close()`: `NULL`, invisibly.
#' @examples
#' \dontrun{
#' client <- mcp_client(
#'   "Rscript",
#'   c(
#'     "-e",
#'     "runlog::run_mcp_server()"
#'   )
#' )
#' mcp_request(
#'   client,
#'   "tools/list"
#' )
#' mcp_close(
#'   client
#' )
#' }
#' @export
mcp_client <- function(
  command,
  args = character(),
  timeout = 90,
  answer = NULL,
  sample = NULL,
  roots = NULL
) {
  stdio_client(
    command,
    args,
    timeout,
    answer,
    sample,
    roots
  )
}

#' @rdname mcp_client
#' @export
mcp_request <- function(
  client,
  method,
  params = NULL
) {
  if (startsWith(method, "notifications/")) {
    notification <- list(
      jsonrpc = "2.0",
      method = method
    )
    notification$params <- params
    client_send(
      client,
      notification
    )
    return(
      invisible()
    )
  }
  request_result(
    client,
    method,
    params
  )
}

#' @rdname mcp_client
#' @export
mcp_close <- function(
  client
) {
  client_stop(
    client
  )
}
