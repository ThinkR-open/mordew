removed_methods <- c(
  "initialize",
  "ping",
  "logging/setLevel",
  "resources/subscribe",
  "resources/unsubscribe",
  "tasks/result",
  "tasks/list"
)

static_hints <- list(
  ttlMs = 3600000L,
  cacheScope = "public"
)

cache_hints <- list(
  "server/discover" = static_hints,
  "tools/list" = static_hints,
  "prompts/list" = static_hints,
  "resources/list" = static_hints,
  "resources/templates/list" = static_hints,
  "skills/list" = static_hints,
  "skills/get" = static_hints,
  "resources/directory/read" = static_hints,
  "resources/read" = list(
    ttlMs = 0L,
    cacheScope = "private"
  )
)

modern_respond <- function(
  message,
  front,
  peer
) {
  rejected <- request_error(
    message
  )
  if (!is.null(rejected)) {
    return(
      rpc_response(
        message[["id"]],
        rejected
      )
    )
  }
  inputs <- request_answers(
    front,
    message
  )
  if (!is.null(inputs$error)) {
    return(
      rpc_response(
        message[["id"]],
        inputs$error
      )
    )
  }
  level <- meta_field(
    message,
    "io.modelcontextprotocol/logLevel"
  )
  peer <- new_peer(
    peer$scope,
    client_capabilities(
      message
    ),
    peer$send,
    list2env(
      list(
        level = if (is.null(level)) "off" else level
      )
    ),
    peer$on_close
  )
  peer$answers <- inputs$answers
  response <- if (identical(message[["method"]], "server/discover")) {
    rpc_response(
      message[["id"]],
      discover(
        front$server
      )
    )
  } else if (isTRUE(message[["method"]] %in% removed_methods)) {
    rpc_response(
      message[["id"]],
      method_not_found(
        message[["method"]]
      )
    )
  } else if (identical(message[["method"]], "subscriptions/listen")) {
    listen_subscription(
      front,
      peer,
      message
    )
  } else {
    dispatch(
      message,
      front,
      peer
    )
  }
  finish <- function(response) {
    complete_result(
      url_request(
        seal_inputs(
          response,
          front,
          message,
          peer$answers,
          peer$client
        ),
        message
      ),
      front$server,
      message[["method"]],
      front$registry
    )
  }
  if (promises::is.promise(response)) {
    return(
      promises::then(
        response,
        finish
      )
    )
  }
  finish(
    response
  )
}

discover <- function(
  server
) {
  list(
    result = list(
      supportedVersions = supported_versions,
      capabilities = c(
        core_capabilities(),
        list(
          extensions = c(
            tasks_extension(),
            if (length(server$skills) > 0) {
              list(
                "io.modelcontextprotocol/skills" = list(
                  directoryRead = TRUE
                )
              )
            }
          )
        )
      ),
      instructions = server$instructions
    )
  )
}

complete_result <- function(
  response,
  server,
  method,
  registry
) {
  if (isTRUE(response$error$code == -32002)) {
    response$error$code <- -32602
  }
  hints <- cache_hints[[method]]
  if (!is.null(response$result)) {
    if (identical(method, "tools/list")) {
      response$result$tools <- lapply(
        response$result$tools,
        function(tool) {
          tool$execution <- NULL
          tool
        }
      )
      if (
        !identical(
          visible_tools(
            registry,
            NULL
          ),
          registry
        )
      ) {
        hints$cacheScope <- "private"
      }
    }
    if (is.null(response$result$resultType)) {
      response$result <- c(
        response$result,
        hints
      )
      response$result$resultType <- "complete"
    }
    response$result[["_meta"]][[
      "io.modelcontextprotocol/serverInfo"
    ]] <- if (identical(method, "server/discover")) {
      server_info(
        server
      )
    } else {
      server[c(
        "name",
        "version"
      )]
    }
  }
  response
}

url_request <- function(
  response,
  message
) {
  if (!isTRUE(response$error$code == -32042)) {
    return(
      response
    )
  }
  if (identical(message[["method"]], "completion/complete")) {
    return(
      failure_response(
        message,
        "A completion cannot ask the user to open a web page."
      )
    )
  }
  elicitation <- response$error$data$elicitations[[1]]
  answers <- as.list(
    message[["params"]][["inputResponses"]]
  )
  accepted <- vapply(
    answers[grepl("^([A-Za-z0-9_-]+[.])?page-", names(answers))],
    function(answer) {
      identical(answer$action, "accept")
    },
    logical(1)
  )
  if (!all(accepted)) {
    return(
      failure_response(
        message,
        page_declined
      )
    )
  }
  rpc_response(
    message[["id"]],
    if (
      !url_supported(
        client_capabilities(
          message
        )
      )
    ) {
      missing_url()
    } else {
      input_required(
        elicitation$elicitationId,
        elicitation[c(
          "mode",
          "message",
          "url"
        )]
      )
    }
  )
}
