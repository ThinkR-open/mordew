front_text <- function(
  text,
  front
) {
  as.character(
    json_line(
      answered(
        text,
        front
      )
    )
  )
}

answered <- function(
  text,
  front
) {
  response <- front_respond(
    text,
    front
  )
  if (promises::is.promise(response)) {
    return(
      settle(
        response
      )
    )
  }
  response
}

# runs the calls of the front in this process, as a worker would
in_process_front <- function(
  ...,
  envir = NULL,
  env = parent.frame()
) {
  front <- new_front(
    ...,
    pool = new_pool(
      "runlog",
      1,
      60,
      0
    )
  )
  local_mocked_bindings(
    served = function(package) {
      list(
        registry = front$registry,
        envir = envir,
        resources = front$resources,
        prompts = front$prompts
      )
    },
    in_worker = function(message, package, server, timeout, call) {
      call$end()
      promises::promise_resolve(
        worker_respond(
          message,
          package,
          server,
          .libPaths()
        )
      )
    },
    .env = env
  )
  front
}

modern_meta <- '"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{}'

modern_request <- function(
  method,
  params = "",
  meta = modern_meta
) {
  paste0(
    '{"jsonrpc":"2.0","id":1,"method":"',
    method,
    '","params":{',
    params,
    '"_meta":{',
    meta,
    "}}}"
  )
}

runlog_server <- list(
  name = "runlog",
  version = "0.1.0",
  instructions = "Answers about runs."
)

identity_meta <- '"_meta":{"io.modelcontextprotocol/serverInfo":{"name":"runlog","version":"0.1.0"}}'

tasks_meta <- '"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{"extensions":{"io.modelcontextprotocol/tasks":{}}}'

url_meta <- '"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":{"elicitation":{"url":{}}}'

url_front <- function(
  env = parent.frame()
) {
  envir <- new.env()
  envir$key_page <- function(...) {
    elicit_url(
      "https://runlog.example/key",
      "Give runlog your API key.",
      "runlog-key"
    )
  }
  in_process_front(
    runlog_server,
    envir = envir,
    env = env,
    resources = list(
      "runlog://key" = list(
        fun = "key_page",
        returns = "text",
        resource = list(
          uri = "runlog://key",
          name = "key"
        )
      ),
      "runlog://runs/{year}" = list(
        fun = "key_page",
        resource = list(
          uriTemplate = "runlog://runs/{year}"
        ),
        complete = list(
          year = "key_page"
        )
      )
    )
  )
}

asking_peer <- function(
  scope = "s1",
  client = list(
    elicitation = empty_object()
  )
) {
  peer <- new_peer(
    scope,
    client
  )
  peer$sent <- list()
  peer$send <- function(message) {
    peer$sent[[length(peer$sent) + 1]] <- message
  }
  peer
}

answer_body <- function(
  id,
  result = NULL,
  error = NULL
) {
  as.character(
    json_line(
      Filter(
        Negate(
          is.null
        ),
        list(
          jsonrpc = "2.0",
          id = id,
          result = result,
          error = error
        )
      )
    )
  )
}

result_text <- function(
  response
) {
  response$result$content[[1]]$text
}
