#' Tell the clients that a resource changed
#'
#' Sends `notifications/resources/updated` to the MCP clients subscribed to
#' a resource, while a tool, a resource, a prompt or a completion function
#' runs, so they read it again. Outside a server, it only checks its
#' argument, so the function stays callable anywhere. Over HTTP, a client
#' gets the notification on the stream it opens with a GET.
#'
#' @param uri The URI of the resource that changed, as the clients
#'   subscribed to it.
#'
#' @return `NULL`, invisibly.
#' @export
notify_resource_updated <- function(
  uri
) {
  if (!is_string(uri)) {
    stop(
      "`uri` must be a string.",
      call. = FALSE
    )
  }
  if (!is.null(the$call)) {
    send_front(
      the$call,
      "notifications/resources/updated",
      list(
        uri = uri
      )
    )
  }
  invisible()
}

subscribe <- function(
  front,
  peer,
  message
) {
  params <- message[["params"]]
  uri <- if (is.list(params)) params[["uri"]]
  rpc_response(
    message[["id"]],
    if (!is_string(uri)) {
      rpc_error(
        -32602,
        "Invalid params"
      )
    } else if (is.null(find_resource(uri, front$resources))) {
      rpc_error(
        -32002,
        paste0(
          "Resource not found: ",
          uri
        )
      )
    } else if (is.null(peer$scope)) {
      rpc_error(
        -32603,
        "The server keeps the subscriptions of a session, and this request has none."
      )
    } else {
      peer$session$subscriptions <- if (
        identical(message[["method"]], "resources/subscribe")
      ) {
        union(
          peer$session$subscriptions,
          uri
        )
      } else {
        setdiff(
          peer$session$subscriptions,
          uri
        )
      }
      list(
        result = empty_object()
      )
    }
  )
}
