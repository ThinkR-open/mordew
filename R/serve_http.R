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
    send_reply(
      conn,
      handle_http(
        request_of(
          req
        ),
        front,
        token
      )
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

send_reply <- function(
  conn,
  reply
) {
  if (promises::is.promise(reply)) {
    return(
      promises::then(
        reply,
        function(reply) {
          send_reply(
            conn,
            reply
          )
        }
      )
    )
  }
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
  conn$close()
}
