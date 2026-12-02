#' Tell the clients that a resource changed
#'
#' Sends `notifications/resources/updated` to the MCP clients subscribed to
#' a resource, while a tool, a resource, a prompt or a completion function
#' runs, so they read it again. Outside a server, it only checks its
#' argument, so the function stays callable anywhere. Over HTTP, a client
#' gets the notification on the stream it opens with a GET, or, for a
#' 2026-07-28 client, on the stream of its `subscriptions/listen`.
#'
#' @param uri The URI of the resource that changed, as the clients
#'   subscribed to it.
#'
#' @return `NULL`, invisibly.
#' @examples
#' # Outside a server, it only checks its argument.
#' notify_resource_updated(
#'   "runlog://surfaces"
#' )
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

listen_subscription <- function(
  front,
  peer,
  message
) {
  filter <- message[["params"]][["notifications"]]
  if (
    !is_object(filter) ||
      !is_strings(filter[["resourceSubscriptions"]]) ||
      !is_strings(filter[["taskIds"]])
  ) {
    return(
      rpc_response(
        message[["id"]],
        rpc_error(
          -32602,
          "Invalid params"
        )
      )
    )
  }
  if (
    !is.null(filter[["taskIds"]]) &&
      !tasks_declared(
        client_capabilities(
          message
        )
      )
  ) {
    return(
      rpc_response(
        message[["id"]],
        missing_tasks()
      )
    )
  }
  tasks <- Filter(
    Negate(
      is.null
    ),
    lapply(
      filter[["taskIds"]],
      function(id) {
        if (!is.null(front$tasks)) {
          find_task(
            front$tasks,
            list(
              taskId = id
            ),
            peer$scope
          )
        }
      }
    )
  )
  agreed <- Filter(
    Negate(
      is.null
    ),
    list(
      resourceSubscriptions = if (!is.null(filter[["resourceSubscriptions"]])) {
        Filter(
          function(uri) {
            !is.null(
              find_resource(
                uri,
                front$resources
              )
            )
          },
          filter[["resourceSubscriptions"]]
        )
      },
      taskIds = if (!is.null(filter[["taskIds"]])) {
        lapply(
          tasks,
          function(task) {
            task$id
          }
        )
      }
    )
  )
  key <- nanonext::random(
    8
  )
  subscription <- list2env(
    list(
      scope = peer$scope,
      id = message[["id"]],
      subscriptions = unlist(
        agreed$resourceSubscriptions
      )
    )
  )
  subscription$notify <- function(notification) {
    notification$params[["_meta"]] <- c(
      notification$params[["_meta"]],
      list(
        "io.modelcontextprotocol/subscriptionId" = message[["id"]]
      )
    )
    peer$send(
      notification
    )
  }
  subscription$notify(
    list(
      jsonrpc = "2.0",
      method = "notifications/subscriptions/acknowledged",
      params = list(
        notifications = agreed
      )
    )
  )
  front$listeners[[key]] <- subscription
  front$calls[[key]] <- subscription
  stop_on_close(
    front,
    peer,
    key
  )
  for (task in tasks) {
    task$listeners[[key]] <- subscription
  }
  promises::promise(
    function(resolve, reject) {
      subscription$cancel <- function() {
        front$listeners[[key]] <- NULL
        front$calls[[key]] <- NULL
        for (task in tasks) {
          task$listeners[[key]] <- NULL
        }
        resolve(
          NULL
        )
      }
    }
  )
}

is_strings <- function(
  x
) {
  is.null(x) ||
    (is.list(x) &&
      all(
        vapply(
          x,
          is_string,
          logical(1)
        )
      ))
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
