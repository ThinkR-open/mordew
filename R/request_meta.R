modern_version <- "2026-07-28"

supported_versions <- c(
  modern_version,
  "2025-11-25"
)

page_declined <- "The user did not open the web page this request needs."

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
    !is_object(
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

core_capabilities <- function() {
  list(
    tools = empty_object(),
    resources = list(
      subscribe = TRUE
    ),
    prompts = empty_object(),
    completions = empty_object(),
    logging = empty_object()
  )
}

method_not_found <- function(
  method
) {
  rpc_error(
    -32601,
    paste0(
      "Method not found: ",
      method
    )
  )
}

form_supported <- function(
  client
) {
  elicitation <- client[["elicitation"]]
  is.list(elicitation) &&
    (length(elicitation) == 0 || !is.null(elicitation[["form"]]))
}

url_supported <- function(
  client
) {
  elicitation <- client[["elicitation"]]
  is.list(elicitation) && !is.null(elicitation[["url"]])
}
