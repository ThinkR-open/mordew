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
      tryCatch(
        handle_http(
          request_of(
            req
          ),
          front,
          token,
          stream
        ),
        error = function(error) {
          message(
            conditionMessage(
              error
            )
          )
          http_response(
            500L
          )
        }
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
    body = utf8_text(
      req$body
    )
  )
}

utf8_text <- function(
  bytes
) {
  text <- rawToChar(
    bytes
  )
  Encoding(text) <- "UTF-8"
  text
}

new_stream <- function(
  conn
) {
  stream <- new.env()
  stream$conn <- conn
  stream$open <- FALSE
  stream$closed <- FALSE
  stream$events <- character()
  stream$count <- 0
  stream$send <- function(message) {
    if (stream$closed) {
      return()
    }
    if (!stream$open) {
      open_stream(
        stream
      )
    }
    write_event(
      stream,
      as.character(
        json_line(
          message
        )
      )
    )
  }
  stream
}

open_stream <- function(
  stream
) {
  stream$open <- TRUE
  start_events(
    stream$conn
  )
  keep_alive(
    stream
  )
  if (!is.null(stream$session)) {
    stream$id <- nanonext::random(
      8
    )
    stream$session$streams[[stream$id]] <- stream
    write_event(
      stream,
      ""
    )
  }
}

start_events <- function(
  conn
) {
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
  conn$set_header(
    "X-Accel-Buffering",
    "no"
  )
}

write_event <- function(
  stream,
  data
) {
  event <- nanonext::format_sse(
    data = data,
    id = if (!is.null(stream$id)) {
      paste0(
        stream$id,
        "-",
        stream$count
      )
    }
  )
  if (!is.null(stream$id)) {
    stream$count <- stream$count + 1
    stream$events <- utils::tail(
      c(
        stream$events,
        event
      ),
      1000
    )
  }
  deliver(
    stream,
    event
  )
}

deliver <- function(
  stream,
  event
) {
  sent <- tryCatch(
    stream$conn$send(
      event
    ),
    error = identity
  )
  failed <- inherits(sent, "error") || nanonext::is_error_value(sent)
  lost <- stream$on_lost
  if (failed && !is.null(lost)) {
    stream$on_lost <- NULL
    lost()
  }
  !failed
}

keep_alive <- function(
  stream,
  every = 15
) {
  later::later(
    function() {
      listening <- identical(
        stream$session$listening,
        stream
      )
      if (stream$closed || (is.null(stream$on_lost) && !listening)) {
        return()
      }
      if (deliver(stream, ":\n\n") && listening) {
        stream$session$seen <- Sys.time()
      }
      keep_alive(
        stream,
        every
      )
    },
    every
  )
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
  if (!is.null(reply$stream)) {
    return(
      resume(
        conn,
        reply$stream,
        reply$after
      )
    )
  }
  if (!is.null(reply$listen)) {
    return(
      listen(
        stream,
        reply$listen
      )
    )
  }
  stream$closed <- TRUE
  if (!stream$open) {
    conn$set_status(
      reply$status
    )
    conn$set_header(
      "Connection",
      "close"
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
    return(
      conn$close()
    )
  }
  if (nzchar(reply$body)) {
    write_event(
      stream,
      reply$body
    )
  }
  if (!is.null(stream$id)) {
    later::later(
      function() {
        stream$session$streams[[stream$id]] <- NULL
      },
      300
    )
  }
  stream$conn$close()
}

listen <- function(
  stream,
  session
) {
  close_listening(
    session
  )
  stream$session <- session
  session$listening <- stream
  session$notify <- stream$send
  open_stream(
    stream
  )
}

close_listening <- function(
  session
) {
  stream <- session$listening
  if (!is.null(stream)) {
    stream$closed <- TRUE
    stream$conn$close()
    session$streams[[stream$id]] <- NULL
  }
}

resume <- function(
  conn,
  stream,
  after
) {
  stream$conn$close()
  stream$conn <- conn
  start_events(
    conn
  )
  numbers <- stream$count -
    rev(
      seq_along(
        stream$events
      )
    )
  for (event in stream$events[numbers > after]) {
    deliver(
      stream,
      event
    )
  }
  if (stream$closed) {
    conn$close()
  }
}
