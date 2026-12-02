modern_version <- "2026-07-28"

supported_versions <- c(
  modern_version,
  "2025-11-25"
)

removed_methods <- c(
  "initialize",
  "ping",
  "logging/setLevel",
  "resources/subscribe",
  "resources/unsubscribe",
  "tasks/result",
  "tasks/list"
)

page_declined <- "The user did not open the web page this request needs."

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
  version <- request_version(
    message
  )
  is.list(message) &&
    !is.null(message[["id"]]) &&
    !is.null(version) &&
    !identical(version, "2025-11-25")
}

client_capabilities <- function(
  message
) {
  meta_field(
    message,
    "io.modelcontextprotocol/clientCapabilities"
  )
}

is_object <- function(
  x
) {
  is.list(x) && !is.null(names(x))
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
  responses <- message[["params"]][["inputResponses"]]
  if (!identical(version, modern_version)) {
    unsupported_version(
      version
    )
  } else if (
    !is.list(
      client_capabilities(
        message
      )
    )
  ) {
    rpc_error(
      -32602,
      "The request has no io.modelcontextprotocol/clientCapabilities in its _meta."
    )
  } else if (!is.null(level) && !is_level(level)) {
    invalid_level()
  } else if (
    !is.null(responses) &&
      !(is_object(responses) &&
        all(
          vapply(
            responses,
            is_object,
            logical(1)
          )
        ))
  ) {
    rpc_error(
      -32602,
      "The inputResponses of the request must be an object of results."
    )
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
      text,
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
      capabilities = list(
        tools = empty_object(),
        resources = list(
          subscribe = TRUE
        ),
        prompts = empty_object(),
        completions = empty_object(),
        logging = empty_object(),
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
  answer <- message[["params"]][["inputResponses"]][[
    elicitation$elicitationId
  ]]
  if (!is.null(answer) && !identical(answer$action, "accept")) {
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

input_required <- function(
  key,
  params,
  method = "elicitation/create"
) {
  list(
    result = list(
      resultType = "input_required",
      inputRequests = input_requests(
        key,
        params,
        method
      )
    )
  )
}

input_requests <- function(
  key,
  params,
  method = "elicitation/create"
) {
  structure(
    list(
      list(
        method = method,
        params = params
      )
    ),
    names = key
  )
}

missing_url <- function() {
  missing_capability(
    "the url mode of elicitation",
    list(
      elicitation = list(
        url = empty_object()
      )
    )
  )
}

missing_capability <- function(
  need,
  required
) {
  error <- rpc_error(
    -32021,
    paste0(
      "This request needs ",
      need,
      ", which the client did not declare."
    )
  )
  error$error$data <- list(
    requiredCapabilities = required
  )
  error
}

tasks_extension <- function() {
  list(
    "io.modelcontextprotocol/tasks" = empty_object()
  )
}

tasks_declared <- function(
  client
) {
  extensions <- client[["extensions"]]
  is.list(extensions) &&
    !is.null(extensions[["io.modelcontextprotocol/tasks"]])
}

missing_tasks <- function() {
  missing_capability(
    "the io.modelcontextprotocol/tasks extension",
    list(
      extensions = tasks_extension()
    )
  )
}
