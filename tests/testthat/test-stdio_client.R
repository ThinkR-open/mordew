initialized <- paste0(
  '{"jsonrpc":"2.0","id":1,"result":{"protocolVersion":"2025-11-25",',
  '"capabilities":{"tools":{}},"serverInfo":{"name":"fake","version":"1.0.0"}}}'
)

fake_server <- function(
  ...,
  timeout = 10,
  answer = NULL,
  sample = NULL,
  roots = NULL,
  apps = FALSE,
  env = parent.frame()
) {
  skip_if_not_installed(
    "processx"
  )
  script <- withr::local_tempfile(
    fileext = ".R",
    .local_envir = env
  )
  writeLines(
    c(
      'input <- file("stdin", open = "r")',
      "reply <- function(line) {",
      "  writeLines(line)",
      "  flush(stdout())",
      "}",
      ...
    ),
    script
  )
  client <- stdio_client(
    file.path(
      R.home(
        "bin"
      ),
      "Rscript"
    ),
    c(
      "--no-init-file",
      script
    ),
    timeout = timeout,
    answer = answer,
    sample = sample,
    roots = roots,
    apps = apps
  )
  withr::defer(
    client_stop(
      client
    ),
    envir = env
  )
  client
}

answer_initialize <- c(
  "readLines(input, n = 1)",
  sprintf(
    "reply(%s)",
    deparse(
      initialized
    )
  ),
  "readLines(input, n = 1)"
)

test_that("stdio_client() opens an MCP 2025-11-25 session", {
  received <- withr::local_tempfile()
  client <- fake_server(
    "first <- readLines(input, n = 1)",
    sprintf(
      "reply(%s)",
      deparse(
        initialized
      )
    ),
    "second <- readLines(input, n = 1)",
    sprintf(
      "writeLines(c(first, second), %s)",
      deparse(
        received
      )
    ),
    "readLines(input)"
  )

  client_stop(
    client
  )
  messages <- lapply(
    readLines(
      received
    ),
    jsonlite::fromJSON,
    simplifyVector = FALSE
  )

  expect_equal(
    client$server$serverInfo$name,
    "fake"
  )
  expect_equal(
    messages[[1]]$method,
    "initialize"
  )
  expect_equal(
    messages[[1]]$params$protocolVersion,
    "2025-11-25"
  )
  expect_equal(
    messages[[1]]$params$clientInfo$name,
    "mordew"
  )
  expect_equal(
    messages[[2]],
    list(
      jsonrpc = "2.0",
      method = "notifications/initialized"
    )
  )
})

test_that("client_request() returns the response carrying its id", {
  client <- fake_server(
    answer_initialize,
    "readLines(input, n = 1)",
    "reply('{\"jsonrpc\":\"2.0\",\"id\":7,\"result\":{}}')",
    "reply('{\"jsonrpc\":\"2.0\",\"method\":\"notifications/message\"}')",
    "reply('not json')",
    "reply('{\"jsonrpc\":\"2.0\",\"id\":2,\"result\":{\"tools\":[]}}')",
    "readLines(input)"
  )

  expect_equal(
    client_request(
      client,
      "tools/list"
    ),
    list(
      jsonrpc = "2.0",
      id = 2L,
      result = list(
        tools = list()
      )
    )
  )
})

test_that("client_request() does not read the file that a line of the server names", {
  response <- withr::local_tempfile()
  writeLines(
    '{"jsonrpc":"2.0","id":2,"result":{"tools":[{"name":"from_file"}]}}',
    response
  )
  client <- fake_server(
    answer_initialize,
    "readLines(input, n = 1)",
    sprintf(
      "reply(%s)",
      deparse(
        response
      )
    ),
    "reply('{\"jsonrpc\":\"2.0\",\"id\":2,\"result\":{\"tools\":[]}}')",
    "readLines(input)"
  )

  expect_equal(
    client_request(
      client,
      "tools/list"
    ),
    list(
      jsonrpc = "2.0",
      id = 2L,
      result = list(
        tools = list()
      )
    )
  )
})

test_that("client_request() reassembles a response sent in pieces", {
  client <- fake_server(
    answer_initialize,
    "readLines(input, n = 1)",
    "cat('{\"jsonrpc\":\"2.0\",\"id\":2,')",
    "flush(stdout())",
    "Sys.sleep(0.5)",
    "reply('\"result\":{}}')",
    "readLines(input)"
  )

  expect_equal(
    client_request(
      client,
      "ping"
    )$id,
    2L
  )
})

test_that("client_request() sends a request larger than the pipe buffer", {
  client <- fake_server(
    answer_initialize,
    "line <- readLines(input, n = 1)",
    paste0(
      "reply(sprintf('{\"jsonrpc\":\"2.0\",\"id\":2,\"result\":{\"bytes\":%d}}', ",
      "nchar(line, 'bytes')))"
    ),
    "readLines(input)"
  )

  expect_gt(
    client_request(
      client,
      "tools/call",
      list(
        name = "echo",
        arguments = list(
          text = strrep(
            "a",
            1e6
          )
        )
      )
    )$result$bytes,
    1e6
  )
})

test_that("client_request() fails when the server does not answer in time", {
  client <- fake_server(
    answer_initialize,
    "readLines(input, n = 1)",
    "Sys.sleep(30)",
    timeout = 1
  )

  expect_error(
    client_request(
      client,
      "tools/list"
    ),
    "The server did not answer `tools/list` within 1 seconds."
  )
})

test_that("client_request() reports a server that stops while it is sent a request", {
  client <- fake_server(
    answer_initialize,
    "message('gone')",
    "quit(status = 1)"
  )

  expect_error(
    client_request(
      client,
      "tools/call",
      list(
        text = strrep(
          "a",
          1e6
        )
      )
    ),
    "The server stopped (exit status 1).\ngone",
    fixed = TRUE
  )
})

test_that("client_request() fails when the server does not read a request in time", {
  # On Windows, processx's write does not return until the server reads or exits.
  skip_on_os(
    "windows"
  )
  client <- fake_server(
    answer_initialize,
    "Sys.sleep(30)",
    timeout = 1
  )

  expect_error(
    client_request(
      client,
      "tools/call",
      list(
        text = strrep(
          "a",
          1e6
        )
      )
    ),
    "The server did not answer `tools/call` within 1 seconds."
  )
})

test_that("stdio_client() reports what the server wrote to stderr when it stops", {
  expect_error(
    fake_server(
      "message('boom')",
      "quit(status = 1)"
    ),
    "The server stopped (exit status 1).\nboom",
    fixed = TRUE
  )
})

test_that("stdio_client() refuses a server that answers another protocol version", {
  expect_error(
    fake_server(
      "readLines(input, n = 1)",
      sprintf(
        "reply(%s)",
        deparse(
          sub(
            "2025-11-25",
            "2025-06-18",
            initialized
          )
        )
      ),
      "readLines(input)"
    ),
    "The server does not speak MCP 2025-11-25"
  )
})

test_that("client_stop() stops the server", {
  client <- fake_server(
    answer_initialize,
    "readLines(input)"
  )

  client_stop(
    client
  )

  expect_false(
    client$process$is_alive()
  )
})

question <- '{"jsonrpc":"2.0","id":"q1","method":"elicitation/create","params":{"mode":"form","message":"Note?","requestedSchema":{"type":"object","properties":{}}}}'

answered <- function(
  answer,
  request = question,
  sample = NULL,
  roots = NULL
) {
  received <- withr::local_tempfile()
  client <- fake_server(
    "first <- readLines(input, n = 1)",
    sprintf(
      "reply(%s)",
      deparse(
        initialized
      )
    ),
    "readLines(input, n = 2)",
    sprintf(
      "reply(%s)",
      deparse(
        request
      )
    ),
    sprintf(
      "writeLines(c(first, readLines(input, n = 1)), %s)",
      deparse(
        received
      )
    ),
    'reply(\'{"jsonrpc":"2.0","id":2,"result":{}}\')',
    "readLines(input)",
    answer = answer,
    sample = sample,
    roots = roots
  )
  id <- client_request(
    client,
    "tools/call"
  )$id
  client_stop(
    client
  )
  messages <- lapply(
    readLines(
      received
    ),
    jsonlite::fromJSON,
    simplifyVector = FALSE
  )
  list(
    id = id,
    capabilities = messages[[1]]$params$capabilities,
    reply = messages[[2]]
  )
}

test_that("client_request() answers the questions of the server with the answer it was given", {
  expect_identical(
    answered(
      list(
        note = "Tired."
      )
    ),
    list(
      id = 2L,
      capabilities = list(
        elicitation = list(
          form = empty_object()
        )
      ),
      reply = list(
        jsonrpc = "2.0",
        id = "q1",
        result = list(
          action = "accept",
          content = list(
            note = "Tired."
          )
        )
      )
    )
  )
  expect_identical(
    lapply(
      list(
        "decline",
        list()
      ),
      function(answer) {
        answered(
          answer
        )$reply$result
      }
    ),
    list(
      list(
        action = "decline"
      ),
      list(
        action = "accept",
        content = empty_object()
      )
    )
  )
})

test_that("client_request() answers sampling and roots requests with the text and the roots it was given", {
  sampled <- answered(
    NULL,
    '{"jsonrpc":"2.0","id":"q1","method":"sampling/createMessage","params":{"messages":[],"maxTokens":10}}',
    sample = "Hill repeats.",
    roots = "file:///runs"
  )

  expect_identical(
    sampled[c(
      "capabilities",
      "reply"
    )],
    list(
      capabilities = list(
        sampling = empty_object(),
        roots = empty_object()
      ),
      reply = list(
        jsonrpc = "2.0",
        id = "q1",
        result = list(
          role = "assistant",
          content = list(
            type = "text",
            text = "Hill repeats."
          ),
          model = "mordew",
          stopReason = "endTurn"
        )
      )
    )
  )
  expect_identical(
    answered(
      NULL,
      '{"jsonrpc":"2.0","id":"q1","method":"roots/list","params":{}}',
      roots = c(
        "file:///runs",
        "file:///shoes"
      )
    )$reply$result,
    list(
      roots = list(
        list(
          uri = "file:///runs"
        ),
        list(
          uri = "file:///shoes"
        )
      )
    )
  )
})

test_that("client_request() does not take a request of the server for its response when their ids are the same", {
  expect_identical(
    answered(
      NULL,
      '{"jsonrpc":"2.0","id":2,"method":"roots/list","params":{}}',
      roots = "file:///runs"
    )[c(
      "id",
      "reply"
    )],
    list(
      id = 2L,
      reply = list(
        jsonrpc = "2.0",
        id = 2L,
        result = list(
          roots = list(
            list(
              uri = "file:///runs"
            )
          )
        )
      )
    )
  )
})

test_that("client_request() answers a ping of the server, and -32601 to a request it does not know", {
  expect_identical(
    answered(
      NULL,
      '{"jsonrpc":"2.0","id":"q1","method":"ping"}'
    )$reply,
    list(
      jsonrpc = "2.0",
      id = "q1",
      result = empty_object()
    )
  )
  expect_identical(
    answered(
      NULL,
      '{"jsonrpc":"2.0","id":"q1","method":"runs/refresh"}'
    )$reply,
    list(
      jsonrpc = "2.0",
      id = "q1",
      error = list(
        code = -32601L,
        message = "Method not found: runs/refresh"
      )
    )
  )
})

test_that("stdio_client() stops the server when it does not answer initialize", {
  skip_if_not_installed(
    "processx"
  )
  skip_on_os(
    "windows"
  )
  pid <- withr::local_tempfile()

  expect_error(
    stdio_client(
      "sh",
      c(
        "-c",
        paste0(
          "echo $$ > ",
          shQuote(
            pid
          ),
          "; exec sleep 30"
        )
      ),
      timeout = 2
    ),
    "did not answer `initialize` within 2 seconds",
    fixed = TRUE
  )
  expect_false(
    tools::pskill(
      as.integer(
        readLines(
          pid
        )
      ),
      0
    )
  )
})

test_that("client_request() tells the server that it gave up a request that got no answer in time", {
  received <- withr::local_tempfile()
  client <- fake_server(
    answer_initialize,
    "readLines(input, n = 1)",
    sprintf(
      "writeLines(readLines(input, n = 1), %s)",
      deparse(
        received
      )
    ),
    "readLines(input)",
    timeout = 1
  )

  expect_error(
    client_request(
      client,
      "tools/list"
    ),
    "The server did not answer `tools/list` within 1 seconds."
  )
  client_stop(
    client
  )
  expect_identical(
    jsonlite::fromJSON(
      readLines(
        received
      ),
      simplifyVector = FALSE
    ),
    list(
      jsonrpc = "2.0",
      method = "notifications/cancelled",
      params = list(
        requestId = 2L,
        reason = "The client waited 1 seconds for the answer."
      )
    )
  )
})

test_that("client_request() answers -32601 to a request for what the client did not declare", {
  refused <- function(
    method
  ) {
    answered(
      NULL,
      paste0(
        '{"jsonrpc":"2.0","id":"q1","method":"',
        method,
        '","params":{}}'
      )
    )$reply$error
  }

  expect_identical(
    lapply(
      c(
        "elicitation/create",
        "sampling/createMessage",
        "roots/list"
      ),
      refused
    ),
    lapply(
      c(
        "elicitation/create",
        "sampling/createMessage",
        "roots/list"
      ),
      function(method) {
        list(
          code = -32601L,
          message = paste0(
            "Method not found: ",
            method
          )
        )
      }
    )
  )
})

test_that("client_stop() asks a server that does not stop with its input to terminate, before it kills it", {
  skip_on_os(
    "windows"
  )
  client <- fake_server(
    answer_initialize,
    "Sys.sleep(60)",
    timeout = 1
  )

  client_stop(
    client
  )

  expect_identical(
    client$process$get_exit_status(),
    -15L
  )
})

test_that("client_request() reads a response of 4 MB well within the timeout", {
  client <- fake_server(
    answer_initialize,
    "readLines(input, n = 1)",
    "reply(paste0('{\"jsonrpc\":\"2.0\",\"id\":2,\"result\":{\"text\":\"', strrep('a', 4e6), '\"}}'))",
    "readLines(input)",
    timeout = 10
  )

  expect_identical(
    nchar(
      client_request(
        client,
        "ping"
      )$result$text
    ),
    4000000L
  )
})

test_that("client_stop() stops the processes the server started, as a server started through sh -c", {
  skip_on_os(
    "windows"
  )
  skip_if_not_installed(
    "processx"
  )
  script <- withr::local_tempfile(
    fileext = ".R"
  )
  pid <- withr::local_tempfile()
  writeLines(
    c(
      sprintf(
        "writeLines(as.character(Sys.getpid()), %s)",
        deparse(
          pid
        )
      ),
      'input <- file("stdin", open = "r")',
      "readLines(input, n = 1)",
      sprintf(
        "writeLines(%s)",
        deparse(
          initialized
        )
      ),
      "flush(stdout())",
      "readLines(input, n = 1)",
      "tools::pskill(Sys.getpid(), 0)",
      "repeat Sys.sleep(1)"
    ),
    script
  )
  client <- stdio_client(
    "sh",
    c(
      "-c",
      paste(
        shQuote(
          file.path(
            R.home(
              "bin"
            ),
            "Rscript"
          )
        ),
        "--no-init-file",
        shQuote(
          script
        ),
        "; sleep 60"
      )
    ),
    timeout = 1
  )

  client_stop(
    client
  )
  Sys.sleep(
    0.5
  )

  expect_false(
    tools::pskill(
      as.integer(
        readLines(
          pid
        )
      ),
      0
    )
  )
})

test_that("mcp_request() sends a notification without an id", {
  received <- withr::local_tempfile()
  client <- fake_server(
    answer_initialize,
    sprintf(
      "writeLines(readLines(input, n = 1), %s)",
      deparse(
        received
      )
    ),
    "readLines(input)"
  )

  expect_null(
    mcp_request(
      client,
      "notifications/roots/list_changed"
    )
  )
  client_stop(
    client
  )
  expect_identical(
    readLines(
      received
    ),
    '{"jsonrpc":"2.0","method":"notifications/roots/list_changed"}'
  )
})

test_that("named_call() sends a named vector as an object, and stdio_client() refuses an answer that is not one", {
  expect_identical(
    as.character(
      json_line(
        named_call(
          "get_runs",
          c(
            year = 2025
          )
        )
      )
    ),
    '{"name":"get_runs","arguments":{"year":2025}}'
  )
  expect_error(
    stdio_client(
      "nothing",
      answer = "accept"
    ),
    "`answer` must be a named list of the fields of the form, `list()`, \"decline\" or \"cancel\".",
    fixed = TRUE
  )
})

test_that("stdio_client() declares MCP Apps when it is asked to", {
  received <- withr::local_tempfile()
  fake_server(
    sprintf(
      "writeLines(readLines(input, n = 1), %s)",
      deparse(
        received
      )
    ),
    sprintf(
      "reply(%s)",
      deparse(
        initialized
      )
    ),
    "readLines(input)",
    apps = TRUE
  )

  expect_identical(
    jsonlite::fromJSON(
      readLines(
        received
      ),
      simplifyVector = FALSE
    )$params$capabilities,
    list(
      extensions = list(
        "io.modelcontextprotocol/ui" = list(
          mimeTypes = list(
            "text/html;profile=mcp-app"
          )
        )
      )
    )
  )
})
