handle_http <- function(
  request,
  front = new_front(),
  token = NULL,
  stream = list(
    send = ignore_message
  )
) {
  reply <- reply_from_headers(
    request,
    token
  )
  if (!is.null(reply)) {
    return(
      reply
    )
  }
  read <- if (request$method == "POST" && request$path == "/mcp") {
    read_message(
      request$body
    )
  }
  if (!is.null(read) && is.null(read$message)) {
    return(
      http_reply(
        read$refusal
      )
    )
  }
  message <- read$message
  rejected <- header_rejection(
    request$headers,
    message,
    front$registry
  )
  if (!is.null(rejected)) {
    return(
      http_reply(
        rpc_response(
          message[["id"]],
          rejected
        ),
        status = 400L
      )
    )
  }
  purge_sessions(
    front
  )
  if (request$path == "/elicitation/complete") {
    return(
      complete_elicitation(
        front,
        request$body
      )
    )
  }
  id <- request$headers[["mcp-session-id"]]
  session <- if (!is.null(id)) front$sessions[[id]]
  if (is.null(session) && is_modern(message)) {
    id <- NULL
  }
  if (!is.null(id) && is.null(session)) {
    return(
      http_response(
        404L
      )
    )
  }
  if (request$method == "DELETE") {
    return(
      end_session(
        front,
        id
      )
    )
  }
  if (!is.null(session)) {
    session$seen <- Sys.time()
  }
  if (request$method == "GET") {
    return(
      listen_or_resume(
        session,
        request$headers[["last-event-id"]]
      )
    )
  }
  answer_post(
    message,
    front,
    id,
    session,
    stream
  )
}

answer_post <- function(
  message,
  front,
  id,
  session,
  stream
) {
  stream$session <- session
  peer <- new_peer(
    id,
    session$client,
    stream$send,
    if (is.null(session)) new.env() else session,
    if (is_modern(message)) {
      function(stop) {
        stream$on_lost <- stop
      }
    } else {
      ignore_message
    }
  )
  response <- front_answer(
    message,
    front,
    peer
  )
  reply <- reply_to(
    response,
    is_modern(
      message
    )
  )
  if (peer$initialized && !is.null(response$result)) {
    reply$headers[["MCP-Session-Id"]] <- open_session(
      front,
      peer$client
    )
  }
  reply
}

open_session <- function(
  front,
  client
) {
  if (length(front$sessions) >= 1024) {
    forget_sessions(
      front,
      oldest_session(
        front
      )
    )
  }
  id <- new_id(
    front$replica
  )
  front$sessions[[id]] <- list2env(
    list(
      client = client,
      seen = Sys.time(),
      notify = ignore_message
    )
  )
  id
}

new_id <- function(
  replica
) {
  paste(
    c(
      replica,
      nanonext::random(
        16
      )
    ),
    collapse = "."
  )
}

oldest_session <- function(
  front
) {
  names(
    which.min(
      vapply(
        front$sessions,
        function(session) {
          as.numeric(
            session$seen
          )
        },
        numeric(1)
      )
    )
  )
}

end_session <- function(
  front,
  id
) {
  if (is.null(id)) {
    return(
      http_response(
        400L
      )
    )
  }
  forget_sessions(
    front,
    id
  )
  http_response(
    200L
  )
}

purge_sessions <- function(
  front
) {
  idle <- vapply(
    front$sessions,
    function(session) {
      difftime(
        Sys.time(),
        session$seen,
        units = "secs"
      ) >
        3600
    },
    logical(1)
  )
  forget_sessions(
    front,
    names(
      front$sessions
    )[idle]
  )
}

forget_sessions <- function(
  front,
  ids
) {
  for (id in ids) {
    close_listening(
      front$sessions[[id]]
    )
    for (call in front$calls) {
      if (identical(call$scope, id) && is.null(call$task)) {
        stop_request(
          call,
          "its session ended"
        )
      }
    }
  }
  drop_tasks(
    front$tasks,
    vapply(
      front$tasks$tasks,
      function(task) {
        isTRUE(task$scope %in% ids)
      },
      logical(1)
    )
  )
  front$sessions[ids] <- NULL
}

listen_or_resume <- function(
  session,
  last
) {
  if (is.null(session)) {
    return(
      http_response(
        405L,
        list(
          Allow = "POST"
        )
      )
    )
  }
  if (is.null(last)) {
    return(
      list(
        listen = session
      )
    )
  }
  resume_stream(
    session,
    last
  )
}

resume_stream <- function(
  session,
  last
) {
  cursor <- regmatches(
    last,
    regexec(
      "^([0-9a-f]{16})-([0-9]+)$",
      last
    )
  )[[1]]
  stream <- if (length(cursor) == 3) session$streams[[cursor[[2]]]]
  if (is.null(stream)) {
    return(
      http_response(
        400L
      )
    )
  }
  list(
    stream = stream,
    after = as.numeric(
      cursor[[3]]
    )
  )
}

name_fields <- list(
  "tools/call" = "name",
  "prompts/get" = "name",
  "resources/read" = "uri",
  "tasks/get" = "taskId",
  "tasks/update" = "taskId",
  "tasks/cancel" = "taskId"
)

header_rejection <- function(
  headers,
  message,
  registry
) {
  header <- headers[["mcp-protocol-version"]]
  if (!is.null(header) && !header %in% supported_versions) {
    return(
      unsupported_version(
        header
      )
    )
  }
  version <- request_version(
    message
  )
  if (!is.null(message[["id"]]) && !identical(header, version)) {
    if (!is.null(version)) {
      return(
        header_mismatch(
          "MCP-Protocol-Version",
          "io.modelcontextprotocol/protocolVersion in _meta"
        )
      )
    }
    if (identical(header, modern_version)) {
      return(
        rpc_error(
          -32602,
          "The request has no io.modelcontextprotocol/protocolVersion in its _meta."
        )
      )
    }
  }
  if (
    !is_modern(
      message
    )
  ) {
    return()
  }
  method <- message[["method"]]
  if (!is_string(method) || !identical(headers[["mcp-method"]], method)) {
    return(
      header_mismatch(
        "Mcp-Method",
        "the method of the request"
      )
    )
  }
  field <- name_fields[[method]]
  if (
    !is.null(field) &&
      !identical(
        header_value(
          headers[["mcp-name"]]
        ),
        message[["params"]][[field]]
      )
  ) {
    return(
      header_mismatch(
        "Mcp-Name",
        "the name or the URI of the request"
      )
    )
  }
  mirrored <- param_mismatch(
    headers,
    message,
    registry
  )
  if (!is.null(mirrored)) {
    return(
      header_mismatch(
        paste0(
          "Mcp-Param-",
          mirrored
        ),
        "the argument it mirrors"
      )
    )
  }
  request_error(
    message
  )
}

param_mismatch <- function(
  headers,
  message,
  registry
) {
  params <- message[["params"]]
  arguments <- params[["arguments"]]
  if (!identical(message[["method"]], "tools/call") || !is.list(arguments)) {
    return()
  }
  properties <- entry_of(
    registry,
    params[["name"]]
  )$tool$inputSchema$properties
  for (name in names(properties)) {
    header <- properties[[name]][["x-mcp-header"]]
    value <- arguments[[name]]
    if (
      !is.null(header) &&
        !is.null(value) &&
        !header_matches(
          header_value(
            headers[[paste0(
              "mcp-param-",
              tolower(
                header
              )
            )]]
          ),
          value
        )
    ) {
      return(
        header
      )
    }
  }
}

header_matches <- function(
  header,
  value
) {
  if (is.numeric(value)) {
    return(
      isTRUE(
        suppressWarnings(
          as.numeric(
            header
          )
        ) ==
          value
      )
    )
  }
  identical(
    header,
    if (is.logical(value)) tolower(value) else value
  )
}

header_mismatch <- function(
  header,
  field
) {
  rpc_error(
    -32020,
    paste0(
      "The ",
      header,
      " header does not match ",
      field,
      "."
    )
  )
}

header_value <- function(
  value
) {
  pattern <- "^=[?]base64[?](.*)[?]=$"
  if (!isTRUE(grepl(pattern, value))) {
    return(
      value
    )
  }
  encoded <- sub(
    pattern,
    "\\1",
    value
  )
  if (
    !grepl(
      "^([A-Za-z0-9+/]{4})*([A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$",
      encoded
    )
  ) {
    return(
      NULL
    )
  }
  tryCatch(
    {
      decoded <- rawToChar(
        jsonlite::base64_dec(
          encoded
        )
      )
      Encoding(decoded) <- "UTF-8"
      decoded
    },
    error = function(error) {
      NULL
    }
  )
}

reply_to <- function(
  response,
  modern = FALSE
) {
  if (promises::is.promise(response)) {
    return(
      promises::then(
        response,
        function(response) {
          if (is.null(response)) {
            return(
              http_response(
                200L,
                list(
                  "Content-Type" = "text/event-stream"
                )
              )
            )
          }
          http_reply(
            response,
            modern
          )
        }
      )
    )
  }
  http_reply(
    response,
    modern
  )
}

reply_from_headers <- function(
  request,
  token
) {
  if (
    !local_origin(
      request$headers[["origin"]]
    )
  ) {
    return(
      http_response(
        403L
      )
    )
  }
  if (
    identical(
      request$path,
      "/health"
    )
  ) {
    if (request$method != "GET") {
      return(
        http_response(
          405L,
          list(
            Allow = "GET"
          )
        )
      )
    }
    return(
      http_response(
        200L,
        list(
          "Content-Type" = "application/json"
        ),
        '{"status":"ok"}'
      )
    )
  }
  if (
    !request$path %in%
      c(
        "/mcp",
        "/elicitation/complete"
      )
  ) {
    return(
      http_response(
        404L
      )
    )
  }
  if (
    !is.null(
      token
    ) &&
      !authorized(
        request$headers[["authorization"]],
        token
      )
  ) {
    return(
      http_response(
        401L,
        list(
          "WWW-Authenticate" = "Bearer"
        )
      )
    )
  }
  allowed <- if (request$path == "/mcp") c("GET", "POST", "DELETE") else "POST"
  if (!request$method %in% allowed) {
    return(
      http_response(
        405L,
        list(
          Allow = paste(
            allowed,
            collapse = ", "
          )
        )
      )
    )
  }
  if (
    request$path == "/mcp" &&
      request$method == "POST" &&
      !grepl(
        "^application/json",
        c(
          request$headers[["content-type"]],
          ""
        )[[1]],
        ignore.case = TRUE
      )
  ) {
    return(
      http_response(
        415L
      )
    )
  }
}

http_reply <- function(
  response,
  modern = FALSE,
  status = if (is.null(response$id)) {
    400L
  } else if (modern && isTRUE(response$error$code == -32601)) {
    404L
  } else if (modern && isTRUE(response$error$code == -32021)) {
    400L
  } else {
    200L
  }
) {
  if (is.null(response)) {
    return(
      http_response(
        202L
      )
    )
  }
  http_response(
    status,
    list(
      "Content-Type" = "application/json"
    ),
    as.character(
      json_line(
        response
      )
    )
  )
}

http_response <- function(
  status,
  headers = list(),
  body = ""
) {
  list(
    status = status,
    headers = headers,
    body = body
  )
}

local_origin <- function(
  origin
) {
  is.null(
    origin
  ) ||
    grepl(
      "^https?://(localhost|127[.]0[.]0[.]1|[[]::1[]])(:[0-9]+)?$",
      origin
    )
}

authorized <- function(
  header,
  token
) {
  is.character(
    header
  ) &&
    grepl(
      "^Bearer ",
      header,
      ignore.case = TRUE
    ) &&
    same_secret(
      substring(
        header,
        8
      ),
      token
    )
}

complete_elicitation <- function(
  front,
  body
) {
  sent <- json_message(
    body
  )
  id <- if (is.list(sent)) sent[["elicitationId"]]
  if (!is_string(id)) {
    return(
      http_response(
        400L
      )
    )
  }
  sessions <- Filter(
    function(session) {
      id %in% session$elicitations
    },
    front$sessions
  )
  if (length(sessions) == 0) {
    return(
      http_response(
        404L
      )
    )
  }
  for (session in sessions) {
    session$elicitations <- setdiff(
      session$elicitations,
      id
    )
    session$notify(
      list(
        jsonrpc = "2.0",
        method = "notifications/elicitation/complete",
        params = list(
          elicitationId = id
        )
      )
    )
  }
  http_response(
    200L
  )
}
