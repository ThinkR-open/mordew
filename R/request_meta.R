modern_version <- "2026-07-28"

supported_versions <- c(
  modern_version,
  "2025-11-25"
)

removed_methods <- c(
  "ping",
  "logging/setLevel",
  "resources/subscribe",
  "resources/unsubscribe"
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
  "resources/read" = list(
    ttlMs = 0L,
    cacheScope = "private"
  )
)

meta_field <- function(
  message,
  key
) {
  params <- if (is.list(message)) message[["params"]]
  meta <- if (is.list(params)) params[["_meta"]]
  if (is.list(meta)) meta[[key]]
}

request_version <- function(
  message
) {
  meta_field(
    message,
    "io.modelcontextprotocol/protocolVersion"
  )
}

is_modern <- function(
  message
) {
  is.list(message) &&
    !is.null(message[["id"]]) &&
    !is.null(
      request_version(
        message
      )
    )
}

request_error <- function(
  message
) {
  version <- request_version(
    message
  )
  level <- meta_field(
    message,
    "io.modelcontextprotocol/logLevel"
  )
  if (!identical(version, modern_version)) {
    unsupported_version(
      version
    )
  } else if (
    !is.list(
      meta_field(
        message,
        "io.modelcontextprotocol/clientCapabilities"
      )
    )
  ) {
    rpc_error(
      -32602,
      "The request has no io.modelcontextprotocol/clientCapabilities in its _meta."
    )
  } else if (!is.null(level) && !is_level(level)) {
    invalid_level()
  }
}

unsupported_version <- function(
  version
) {
  error <- rpc_error(
    -32022,
    "Unsupported protocol version"
  )
  error$error$data <- list(
    supported = supported_versions,
    requested = version
  )
  error
}

modern_respond <- function(
  message,
  text,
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
  level <- meta_field(
    message,
    "io.modelcontextprotocol/logLevel"
  )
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
  } else {
    dispatch(
      message,
      text,
      front,
      new_peer(
        peer$scope,
        send = peer$send,
        session = list2env(
          list(
            level = if (is.null(level)) "off" else level
          )
        )
      )
    )
  }
  if (promises::is.promise(response)) {
    return(
      promises::then(
        response,
        function(response) {
          complete_result(
            response,
            front$server,
            message[["method"]]
          )
        }
      )
    )
  }
  complete_result(
    response,
    front$server,
    message[["method"]]
  )
}

discover <- function(
  server
) {
  list(
    result = list(
      supportedVersions = supported_versions,
      capabilities = list(
        tools = empty_object(),
        resources = empty_object(),
        prompts = empty_object(),
        completions = empty_object(),
        logging = empty_object()
      ),
      instructions = server$instructions
    )
  )
}

complete_result <- function(
  response,
  server,
  method
) {
  if (isTRUE(response$error$code == -32002)) {
    response$error$code <- -32602
  }
  if (!is.null(response$result)) {
    response$result <- c(
      response$result,
      cache_hints[[method]]
    )
    response$result$resultType <- "complete"
    response$result[["_meta"]][[
      "io.modelcontextprotocol/serverInfo"
    ]] <- server[c(
      "name",
      "version"
    )]
  }
  response
}
