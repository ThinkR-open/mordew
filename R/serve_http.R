serve_http <- function(
  host,
  port,
  front,
  token
) {
  nanonext::http_server(
    http_url(
      host,
      port
    ),
    list(
      nanonext::handler_stream(
        "/",
        http_handler(
          front,
          token
        ),
        method = "*",
        prefix = TRUE
      )
    )
  )$serve()
}

http_url <- function(
  host,
  port
) {
  if (grepl(":", host, fixed = TRUE)) {
    host <- paste0(
      "[",
      host,
      "]"
    )
  }
  paste0(
    "http://",
    host,
    ":",
    port
  )
}

http_handler <- function(
  front,
  token
) {
  function(conn, req) {
    stream <- new_stream(
      conn
    )
    send_reply(
      conn,
      handle_http(
        request_of(
          req
        ),
        front,
        token,
        stream$send
      ),
      stream
    )
  }
}

request_of <- function(
  req
) {
  list(
    method = req$method,
    path = sub(
      "[?].*",
      "",
      req$uri
    ),
    headers = as.list(
      stats::setNames(
        req$headers,
        tolower(
          names(
            req$headers
          )
        )
      )
    ),
    body = rawToChar(
      req$body
    )
  )
}

new_stream <- function(
  conn
) {
  stream <- new.env()
  stream$open <- FALSE
  stream$closed <- FALSE
  stream$send <- function(message) {
    if (stream$closed) {
      return()
    }
    if (!stream$open) {
      conn$set_status(
        200L
      )
      conn$set_header(
        "Content-Type",
        "text/event-stream"
      )
      conn$set_header(
        "Cache-Control",
        "no-cache"
      )
      stream$open <- TRUE
    }
    conn$send(
      nanonext::format_sse(
        data = as.character(
          json_line(
            message
          )
        )
      )
    )
  }
  stream
}

send_reply <- function(
  conn,
  reply,
  stream
) {
  if (promises::is.promise(reply)) {
    return(
      promises::then(
        reply,
        function(reply) {
          send_reply(
            conn,
            reply,
            stream
          )
        }
      )
    )
  }
  stream$closed <- TRUE
  if (stream$open) {
    if (nzchar(reply$body)) {
      conn$send(
        nanonext::format_sse(
          data = reply$body
        )
      )
    }
  } else {
    conn$set_status(
      reply$status
    )
    for (name in names(reply$headers)) {
      conn$set_header(
        name,
        reply$headers[[name]]
      )
    }
    conn$send(
      reply$body
    )
  }
  conn$close()
}
