stdio_client <- function(
  command,
  args = character(),
  timeout = 90,
  answer = NULL,
  sample = NULL,
  roots = NULL,
  apps = FALSE
) {
  if (
    !(is.null(answer) ||
      is.list(answer) ||
      identical(answer, "decline") ||
      identical(answer, "cancel"))
  ) {
    stop(
      "`answer` must be a named list of the fields of the form, `list()`, ",
      "\"decline\" or \"cancel\".",
      call. = FALSE
    )
  }
  client <- new.env(
    parent = emptyenv()
  )
  client$timeout <- timeout
  client$answer <- answer
  client$sample <- sample
  client$roots <- roots
  client$apps <- apps
  client$last_id <- 0L
  client$pending <- character()
  client$errors <- tempfile()
  client$process <- processx::process$new(
    command,
    args,
    stdin = "|",
    stdout = "|",
    stderr = client$errors,
    encoding = "UTF-8",
    cleanup_tree = TRUE
  )
  response <- tryCatch(
    client_request(
      client,
      "initialize",
      list(
        protocolVersion = "2025-11-25",
        capabilities = client_capabilities_of(
          client
        ),
        clientInfo = list(
          name = "mordew",
          version = as.character(
            utils::packageVersion(
              "mordew"
            )
          )
        )
      )
    ),
    error = function(error) {
      client$process$kill()
      stop(
        error
      )
    }
  )
  if (
    !identical(
      response$result$protocolVersion,
      "2025-11-25"
    )
  ) {
    client_stop(
      client
    )
    stop(
      "The server does not speak MCP 2025-11-25: ",
      json_line(
        response
      )
    )
  }
  client$server <- response$result
  client_send(
    client,
    list(
      jsonrpc = "2.0",
      method = "notifications/initialized"
    )
  )
  client
}

client_request <- function(
  client,
  method,
  params = NULL
) {
  client$last_id <- client$last_id + 1L
  request <- list(
    jsonrpc = "2.0",
    id = client$last_id,
    method = method
  )
  request$params <- params
  client_send(
    client,
    request
  )
  client_receive(
    client,
    method
  )
}

client_send <- function(
  client,
  message
) {
  left <- charToRaw(
    enc2utf8(
      paste0(
        json_line(
          message
        ),
        "\n"
      )
    )
  )
  deadline <- Sys.time() + client$timeout
  repeat {
    left <- tryCatch(
      client$process$write_input(
        left
      ),
      error = function(
        error
      ) {
        left
      }
    )
    if (length(left) == 0) {
      return(
        invisible()
      )
    }
    if (!client$process$is_alive()) {
      stop_server_stopped(
        client
      )
    }
    if (Sys.time() > deadline) {
      stop_timeout(
        client,
        message$method
      )
    }
    Sys.sleep(
      0.01
    )
  }
}

client_receive <- function(
  client,
  method
) {
  deadline <- Sys.time() + client$timeout
  repeat {
    for (line in take_lines(client)) {
      response <- tryCatch(
        jsonlite::parse_json(
          line
        ),
        error = function(
          error
        ) {
          NULL
        }
      )
      if (
        is.list(
          response
        ) &&
          is.null(
            response[["method"]]
          ) &&
          identical(
            response$id,
            client$last_id
          )
      ) {
        return(
          response
        )
      }
      if (
        is.list(response) &&
          is_string(response$method) &&
          !is.null(response[["id"]])
      ) {
        client_send(
          client,
          c(
            list(
              jsonrpc = "2.0",
              id = response[["id"]]
            ),
            server_request_reply(
              client,
              response$method
            )
          )
        )
      }
    }
    remaining <- as.numeric(
      difftime(
        deadline,
        Sys.time(),
        units = "secs"
      )
    )
    if (remaining <= 0) {
      give_up(
        client,
        method
      )
      stop_timeout(
        client,
        method
      )
    }
    client$process$poll_io(
      ceiling(
        remaining * 1000
      )
    )
    chunk <- client$process$read_output()
    if (!nzchar(chunk) && !client$process$is_incomplete_output()) {
      stop_server_stopped(
        client
      )
    }
    client$pending <- c(
      client$pending,
      chunk
    )
  }
}

take_lines <- function(
  client
) {
  last <- utils::tail(
    client$pending,
    1
  )
  if (!isTRUE(grepl("\n", last, fixed = TRUE))) {
    return(
      character()
    )
  }
  text <- paste(
    client$pending,
    collapse = ""
  )
  lines <- strsplit(
    text,
    "\n",
    fixed = TRUE
  )[[1]]
  if (endsWith(text, "\n")) {
    client$pending <- character()
    return(
      lines
    )
  }
  client$pending <- lines[length(lines)]
  lines[-length(lines)]
}

give_up <- function(
  client,
  method
) {
  if (method != "initialize") {
    try(
      client_send(
        client,
        list(
          jsonrpc = "2.0",
          method = "notifications/cancelled",
          params = list(
            requestId = client$last_id,
            reason = paste(
              "The client waited",
              client$timeout,
              "seconds for the answer."
            )
          )
        )
      ),
      silent = TRUE
    )
  }
}

stop_timeout <- function(
  client,
  method
) {
  stop(
    "The server did not answer `",
    method,
    "` within ",
    client$timeout,
    " seconds.",
    call. = FALSE
  )
}

stop_server_stopped <- function(
  client
) {
  client$process$wait(
    1000
  )
  stop(
    paste(
      c(
        paste0(
          "The server stopped (exit status ",
          toString(
            client$process$get_exit_status()
          ),
          ")."
        ),
        utils::tail(
          readLines(
            client$errors,
            warn = FALSE
          ),
          20
        )
      ),
      collapse = "\n"
    ),
    call. = FALSE
  )
}

client_stop <- function(
  client
) {
  close(
    client$process$get_input_connection()
  )
  client$process$wait(
    client$timeout * 1000
  )
  client$process$signal(
    tools::SIGTERM
  )
  client$process$wait(
    1000
  )
  client$process$kill_tree()
  invisible()
}

client_capabilities_of <- function(
  client
) {
  capabilities <- c(
    if (!is.null(client$answer)) {
      list(
        elicitation = list(
          form = empty_object()
        )
      )
    },
    if (!is.null(client$sample)) {
      list(
        sampling = empty_object()
      )
    },
    if (!is.null(client$roots)) {
      list(
        roots = empty_object()
      )
    },
    if (client$apps) {
      list(
        extensions = list(
          "io.modelcontextprotocol/ui" = list(
            mimeTypes = list(
              app_mime_type
            )
          )
        )
      )
    }
  )
  if (length(capabilities) == 0) empty_object() else capabilities
}

server_request_reply <- function(
  client,
  method
) {
  given <- switch(
    method,
    "elicitation/create" = client$answer,
    "sampling/createMessage" = client$sample,
    "roots/list" = client$roots,
    ping = TRUE
  )
  if (is.null(given)) {
    return(
      rpc_error(
        -32601,
        paste0(
          "Method not found: ",
          method
        )
      )
    )
  }
  switch(
    method,
    "elicitation/create" = list(
      result = elicitation_reply(
        client$answer
      )
    ),
    "sampling/createMessage" = list(
      result = list(
        role = "assistant",
        content = list(
          type = "text",
          text = client$sample
        ),
        model = "mordew",
        stopReason = "endTurn"
      )
    ),
    "roots/list" = list(
      result = list(
        roots = lapply(
          client$roots,
          function(uri) {
            list(
              uri = uri
            )
          }
        )
      )
    ),
    ping = list(
      result = empty_object()
    )
  )
}

elicitation_reply <- function(
  answer
) {
  if (identical(answer, "decline") || identical(answer, "cancel")) {
    return(
      list(
        action = answer
      )
    )
  }
  list(
    action = "accept",
    content = if (length(answer) == 0) empty_object() else answer
  )
}
