serve_stdio <- function(
  input,
  write,
  front
) {
  open <- TRUE
  pending <- 0
  send <- function(message) {
    write(
      as.character(
        json_line(
          message
        )
      )
    )
  }
  peer <- new_peer(
    "stdio",
    send = send
  )
  peer$session$notify <- send
  front$sessions$stdio <- peer$session
  reply <- function(response) {
    if (!is.null(response)) {
      send(
        response
      )
    }
  }
  receive <- function() {
    handled <- promises::then(
      input(),
      function(line) {
        if (is.null(line)) {
          open <<- FALSE
          for (subscription in front$listeners) {
            subscription$cancel()
          }
          return()
        }
        receive()
        if (!nzchar(trimws(line))) {
          return()
        }
        Encoding(line) <- "UTF-8"
        response <- front_respond(
          line,
          front,
          peer
        )
        if (!promises::is.promise(response)) {
          return(
            reply(
              response
            )
          )
        }
        pending <<- pending + 1
        promises::finally(
          promises::then(
            response,
            reply
          ),
          function() {
            pending <<- pending - 1
          }
        )
      }
    )
    promises::catch(
      handled,
      function(error) {
        message(
          conditionMessage(
            error
          )
        )
      }
    )
  }
  receive()
  while (open || pending > 0) {
    later::run_now(
      0.1
    )
  }
}

stdin_input <- function(
  socket = nanonext::read_stdin()
) {
  signal <- nanonext::cv()
  next_line <- function() {
    promises::then(
      nanonext::recv_aio(
        socket,
        mode = "string",
        timeout = 1000,
        cv = signal
      ),
      onFulfilled = function(line) {
        sub(
          "\r?\n$",
          "",
          line
        )
      },
      onRejected = function(error) {
        if (nanonext::stat(socket, "pipes") > 0) {
          next_line()
        }
      }
    )
  }
  next_line
}

respond <- function(
  text,
  server,
  registry,
  envir,
  resources,
  prompts,
  limits = NULL,
  tasks = NULL,
  elicited = NULL,
  scope = NULL
) {
  message <- tryCatch(
    jsonlite::parse_json(
      text
    ),
    error = identity
  )
  if (
    inherits(
      message,
      "error"
    )
  ) {
    return(
      rpc_response(
        NULL,
        rpc_error(
          -32700,
          "Parse error"
        )
      )
    )
  }
  limited <- limited_response(
    message,
    limits,
    scope
  )
  if (!is.null(limited)) {
    return(
      limited
    )
  }
  task <- task_response(
    message,
    text,
    registry,
    tasks,
    scope = scope
  )
  if (!is.null(task)) {
    return(
      task
    )
  }
  stdout_to_stderr(
    handle_message(
      message,
      server,
      registry,
      envir,
      resources,
      prompts,
      elicited
    )
  )
}

stdout_to_stderr <- function(
  code
) {
  sink(
    stderr()
  )
  on.exit(
    sink()
  )
  code
}

json_line <- function(
  message
) {
  jsonlite::toJSON(
    message,
    auto_unbox = TRUE,
    digits = NA,
    null = "null"
  )
}
