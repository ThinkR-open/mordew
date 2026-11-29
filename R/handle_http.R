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
  message <- json_message(
    request$body
  )
  rejected <- version_rejection(
    request$headers[["mcp-protocol-version"]],
    message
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
  stream$session <- session
  peer <- new_peer(
    id,
    session$client,
    stream$send,
    if (is.null(session)) new.env() else session
  )
  response <- front_respond(
    request$body,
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
    id <- nanonext::random(
      16
    )
    front$sessions[[id]] <- list2env(
      list(
        client = peer$client,
        seen = Sys.time(),
        notify = ignore_message
      )
    )
    reply$headers[["MCP-Session-Id"]] <- id
  }
  reply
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
  front$sessions[[id]] <- NULL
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
  front$sessions <- front$sessions[!idle]
}

listen_or_resume <- function(
  session,
  last
) {
  if (is.null(session)) {
    return(
      http_response(
        400L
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

version_rejection <- function(
  header,
  message
) {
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
  if (
    is.list(message) &&
      !is.null(message[["id"]]) &&
      !identical(header, version) &&
      (!is.null(version) || identical(header, modern_version))
  ) {
    return(
      rpc_error(
        -32020,
        "The MCP-Protocol-Version header does not match io.modelcontextprotocol/protocolVersion in _meta."
      )
    )
  }
  if (
    is_modern(
      message
    )
  ) {
    request_error(
      message
    )
  }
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
}

http_reply <- function(
  response,
  modern = FALSE,
  status = if (is.null(response$id)) {
    400L
  } else if (modern && isTRUE(response$error$code == -32601)) {
    404L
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

same_secret <- function(
  given,
  token
) {
  given <- charToRaw(
    given
  )
  token <- charToRaw(
    token
  )
  length(
    given
  ) ==
    length(
      token
    ) &&
    all(
      xor(
        given,
        token
      ) ==
        as.raw(
          0
        )
    )
}
