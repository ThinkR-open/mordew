front_text <- function(
  text,
  front
) {
  as.character(
    json_line(
      front_respond(
        text,
        front
      )
    )
  )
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

url_front <- function() {
  envir <- new.env()
  envir$key_page <- function(...) {
    elicit_url(
      "https://runlog.example/key",
      "Give runlog your API key.",
      "runlog-key"
    )
  }
  new_front(
    runlog_server,
    envir = envir,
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
