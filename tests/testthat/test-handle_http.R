test_that("handle_http() answers a request with its JSON-RPC response", {
  expect_identical(
    handle_http(
      http_request()
    ),
    list(
      status = 200L,
      headers = list(
        "Content-Type" = "application/json"
      ),
      body = '{"jsonrpc":"2.0","id":1,"result":{}}'
    )
  )
})

test_that("handle_http() accepts a notification with 202 and no body", {
  expect_identical(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","method":"notifications/initialized"}'
      )
    ),
    list(
      status = 202L,
      headers = list(),
      body = ""
    )
  )
})

test_that("handle_http() answers a body that is not JSON with 400", {
  response <- handle_http(
    http_request(
      "not json"
    )
  )

  expect_identical(
    response$status,
    400L
  )
  expect_identical(
    response$body,
    '{"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"Parse error"}}'
  )
})

test_that("handle_http() answers a body that is the path of a file with 400", {
  request <- withr::local_tempfile()
  writeLines(
    '{"jsonrpc":"2.0","id":7,"method":"ping"}',
    request
  )
  response <- handle_http(
    http_request(
      request
    )
  )

  expect_identical(
    response$status,
    400L
  )
  expect_identical(
    response$body,
    '{"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"Parse error"}}'
  )
})

test_that("handle_http() answers 405 to another method than GET, POST and DELETE", {
  expect_identical(
    handle_http(
      http_request(
        "",
        method = "PUT"
      )
    ),
    list(
      status = 405L,
      headers = list(
        Allow = "GET, POST, DELETE"
      ),
      body = ""
    )
  )
})

test_that("handle_http() keeps a GET of a session open to send it the messages of the server", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  listen <- function(headers) {
    handle_http(
      http_request(
        "",
        method = "GET",
        headers = headers
      ),
      front
    )
  }

  expect_identical(
    listen(
      list(
        "mcp-session-id" = id
      )
    ),
    list(
      listen = front$sessions[[id]]
    )
  )
  expect_identical(
    listen(
      list()
    ),
    list(
      status = 405L,
      headers = list(
        Allow = "POST"
      ),
      body = ""
    )
  )
})

test_that("handle_http() refuses a request from another origin", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          origin = "https://example.com"
        )
      )
    )$status,
    403L
  )
})

test_that("handle_http() refuses an origin that only starts like a local one", {
  for (origin in c(
    "http://localhost.evil.com",
    "http://127.0.0.1.evil.com",
    "http://localhost:6274.evil.com"
  )) {
    expect_identical(
      handle_http(
        http_request(
          headers = list(
            origin = origin
          )
        )
      )$status,
      403L
    )
  }
})

test_that("handle_http() answers a request from a local origin", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          origin = "http://localhost:6274"
        )
      )
    )$status,
    200L
  )
})

test_that("handle_http() refuses another protocol version, with the versions it supports", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          "mcp-protocol-version" = "2025-06-18"
        )
      )
    ),
    http_response(
      400L,
      list(
        "Content-Type" = "application/json"
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32022,"message":"Unsupported protocol version","data":{"supported":["2026-07-28","2025-11-25"],"requested":"2025-06-18"}}}'
    )
  )
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          "mcp-protocol-version" = "2025-11-25"
        )
      )
    )$status,
    200L
  )
})

test_that("handle_http() serves a 2026-07-28 request that carries a session it does not know", {
  expect_identical(
    handle_http(
      http_request(
        modern_request(
          "tools/list"
        ),
        headers = c(
          modern_headers(
            "tools/list"
          ),
          list(
            "mcp-session-id" = "deadbeef"
          )
        )
      ),
      new_front(
        runlog_server
      )
    )$status,
    200L
  )
})

test_that("handle_http() serves a 2026-07-28 request without a session", {
  reply <- handle_http(
    http_request(
      modern_request(
        "tools/list"
      ),
      headers = modern_headers(
        "tools/list"
      )
    ),
    new_front(
      runlog_server
    )
  )

  expect_identical(
    reply$status,
    200L
  )
  expect_null(
    reply$headers[["MCP-Session-Id"]]
  )
  expect_match(
    reply$body,
    '"resultType":"complete"',
    fixed = TRUE
  )
})

test_that("handle_http() answers 400 and -32020 when the protocol version of the header and of the request differ", {
  mismatch <- function(body, headers) {
    handle_http(
      http_request(
        body,
        headers = headers
      )
    )
  }
  expected <- http_response(
    400L,
    list(
      "Content-Type" = "application/json"
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32020,"message":"The MCP-Protocol-Version header does not match io.modelcontextprotocol/protocolVersion in _meta."}}'
  )

  expect_identical(
    mismatch(
      '{"jsonrpc":"2.0","id":1,"method":"tools/list"}',
      list(
        "mcp-protocol-version" = "2026-07-28"
      )
    ),
    http_response(
      400L,
      list(
        "Content-Type" = "application/json"
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The request has no io.modelcontextprotocol/protocolVersion in its _meta."}}'
    )
  )
  expect_identical(
    mismatch(
      modern_request(
        "tools/list"
      ),
      list(
        "mcp-protocol-version" = "2025-11-25"
      )
    ),
    expected
  )
  expect_identical(
    mismatch(
      modern_request(
        "tools/list"
      ),
      list()
    ),
    expected
  )
  expect_identical(
    mismatch(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}',
      list(
        "mcp-protocol-version" = "2026-07-28"
      )
    )$status,
    202L
  )
})

test_that("handle_http() answers 400 to a 2026-07-28 request it refuses, and 404 to a method it does not know", {
  modern <- function(body, method) {
    handle_http(
      http_request(
        body,
        headers = modern_headers(
          method
        )
      )
    )
  }

  expect_identical(
    modern(
      modern_request(
        "tools/list",
        meta = '"io.modelcontextprotocol/protocolVersion":"2026-07-28"'
      ),
      "tools/list"
    ),
    http_response(
      400L,
      list(
        "Content-Type" = "application/json"
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The request has no io.modelcontextprotocol/clientCapabilities in its _meta."}}'
    )
  )
  expect_identical(
    modern(
      modern_request(
        "nope"
      ),
      "nope"
    ),
    http_response(
      404L,
      list(
        "Content-Type" = "application/json"
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32601,"message":"Method not found: nope"}}'
    )
  )
  expect_identical(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","id":1,"method":"nope"}'
      )
    )$status,
    200L
  )
  expect_identical(
    settle(
      handle_http(
        http_request(
          modern_request(
            "resources/read",
            '"uri":"runlog://key",'
          ),
          headers = modern_headers(
            "resources/read",
            "runlog://key"
          )
        ),
        url_front()
      )
    )$status,
    400L
  )
})

test_that("handle_http() answers 400 and -32020 when an Mcp-Param header differs from the argument it mirrors", {
  front <- in_process_front(
    runlog_server,
    registry = list(
      count_laps = list(
        fun = "count_laps",
        tool = list(
          name = "count_laps",
          inputSchema = list(
            type = "object",
            properties = list(
              surface = list(
                type = "string",
                "x-mcp-header" = "Surface"
              ),
              laps = list(
                type = "integer",
                "x-mcp-header" = "Laps"
              ),
              indoor = list(
                type = "boolean",
                "x-mcp-header" = "Indoor"
              )
            )
          )
        ),
        returns = "text"
      )
    )
  )
  answer <- function(arguments, params) {
    reply <- settle(promises::promise_resolve(handle_http(
      http_request(
        modern_request(
          "tools/call",
          paste0(
            '"name":"count_laps","arguments":',
            arguments,
            ","
          )
        ),
        headers = c(
          modern_headers(
            "tools/call",
            "count_laps"
          ),
          params
        )
      ),
      front
    )))
    list(
      reply$status,
      jsonlite::fromJSON(
        reply$body
      )$error$message
    )
  }
  all <- '{"surface":"road","laps":12,"indoor":true}'
  mirrored <- list(
    "mcp-param-surface" = "road",
    "mcp-param-laps" = "12",
    "mcp-param-indoor" = "true"
  )
  surface <- "The Mcp-Param-Surface header does not match the argument it mirrors."

  expect_identical(
    list(
      answer(
        all,
        mirrored
      ),
      answer(
        all,
        utils::modifyList(
          mirrored,
          list(
            "mcp-param-surface" = "=?base64?cm9hZA==?="
          )
        )
      ),
      answer(
        '{"laps":12,"indoor":true}',
        mirrored[-1]
      ),
      answer(
        all,
        mirrored[-1]
      ),
      answer(
        all,
        utils::modifyList(
          mirrored,
          list(
            "mcp-param-surface" = "=?base64?cm9hZA?="
          )
        )
      ),
      answer(
        all,
        utils::modifyList(
          mirrored,
          list(
            "mcp-param-laps" = "13"
          )
        )
      )
    ),
    list(
      list(
        200L,
        NULL
      ),
      list(
        200L,
        NULL
      ),
      list(
        200L,
        NULL
      ),
      list(
        400L,
        surface
      ),
      list(
        400L,
        surface
      ),
      list(
        400L,
        "The Mcp-Param-Laps header does not match the argument it mirrors."
      )
    )
  )
  expect_identical(
    answer(
      all,
      utils::modifyList(
        mirrored,
        list(
          "mcp-param-laps" = "12.0"
        )
      )
    ),
    list(
      200L,
      NULL
    )
  )
})

test_that("handle_http() answers 400 and -32020 when Mcp-Method or Mcp-Name differs from the request", {
  rejected <- function(body, headers) {
    jsonlite::fromJSON(
      handle_http(
        http_request(
          body,
          headers = headers
        )
      )$body
    )$error$message
  }
  method <- "The Mcp-Method header does not match the method of the request."
  name <- "The Mcp-Name header does not match the name or the URI of the request."

  expect_identical(
    rejected(
      modern_request(
        "tools/list"
      ),
      modern_headers(
        "tools/call"
      )
    ),
    method
  )
  expect_identical(
    rejected(
      modern_request(
        "tools/list"
      ),
      modern_headers(
        NULL
      )
    ),
    method
  )
  expect_identical(
    rejected(
      modern_request(
        "tools/call",
        '"name":"count_laps",'
      ),
      modern_headers(
        "tools/call",
        "echo"
      )
    ),
    name
  )
  expect_identical(
    rejected(
      modern_request(
        "prompts/get",
        '"name":"review_run",'
      ),
      modern_headers(
        "prompts/get"
      )
    ),
    name
  )
  expect_identical(
    rejected(
      modern_request(
        "resources/read",
        '"uri":"runlog://surfaces",'
      ),
      modern_headers(
        "resources/read",
        "runlog://runs"
      )
    ),
    name
  )
  expect_identical(
    rejected(
      modern_request(
        "tools/call",
        '"name":"count_laps",'
      ),
      modern_headers(
        "tools/call",
        "=?base64?%%%?="
      )
    ),
    name
  )
  expect_identical(
    rejected(
      modern_request(
        "tools/call",
        '"name":"count_laps",'
      ),
      modern_headers(
        "tools/call",
        "=?base64?AEE=?="
      )
    ),
    name
  )
})

test_that("handle_http() decodes an Mcp-Name sent in base64", {
  expect_identical(
    handle_http(
      http_request(
        modern_request(
          "tools/call",
          '"name":"Hello, \u4e16\u754c",'
        ),
        headers = modern_headers(
          "tools/call",
          "=?base64?SGVsbG8sIOS4lueVjA==?="
        )
      ),
      new_front(
        runlog_server
      )
    )$status,
    200L
  )
})

test_that("handle_http() answers GET /health with 200", {
  expect_identical(
    handle_http(
      http_request(
        "",
        method = "GET",
        path = "/health"
      )
    ),
    list(
      status = 200L,
      headers = list(
        "Content-Type" = "application/json"
      ),
      body = '{"status":"ok"}'
    )
  )
})

test_that("handle_http() refuses a request without the token", {
  expect_identical(
    handle_http(
      http_request(),
      token = "s3cret"
    ),
    list(
      status = 401L,
      headers = list(
        "WWW-Authenticate" = "Bearer"
      ),
      body = ""
    )
  )
})

test_that("handle_http() refuses a request with another token", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          authorization = "Bearer s3cre"
        )
      ),
      token = "s3cret"
    )$status,
    401L
  )
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          authorization = "s3cret"
        )
      ),
      token = "s3cret"
    )$status,
    401L
  )
})

test_that("handle_http() refuses a token of the same length with another content", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          authorization = "Bearer s3creT"
        )
      ),
      token = "s3cret"
    )$status,
    401L
  )
})

test_that("handle_http() reads the Bearer scheme whatever its case", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          authorization = "bearer s3cret"
        )
      ),
      token = "s3cret"
    )$status,
    200L
  )
})

test_that("handle_http() answers a request with the token", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          authorization = "Bearer s3cret"
        )
      ),
      token = "s3cret"
    )$status,
    200L
  )
})

test_that("handle_http() keeps GET /health open with a token", {
  expect_identical(
    handle_http(
      http_request(
        "",
        method = "GET",
        path = "/health"
      ),
      token = "s3cret"
    )$status,
    200L
  )
})

test_that("handle_http() reads the headers by their exact names", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          authorizationx = "Bearer s3cret"
        )
      ),
      token = "s3cret"
    )$status,
    401L
  )
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          originx = "http://evil.example"
        )
      )
    )$status,
    200L
  )
})

test_that("handle_http() answers 404 on a path that is neither /mcp nor /health", {
  expect_identical(
    vapply(
      c(
        "/",
        "/anything/else"
      ),
      function(path) {
        handle_http(
          http_request(
            path = path
          )
        )$status
      },
      integer(1),
      USE.NAMES = FALSE
    ),
    c(
      404L,
      404L
    )
  )
  expect_identical(
    handle_http(
      http_request(
        "",
        method = "GET",
        path = "/anything/else"
      )
    )$status,
    404L
  )
})

test_that("handle_http() answers 405 on /health for another method than GET", {
  expect_identical(
    handle_http(
      http_request(
        path = "/health"
      )
    ),
    list(
      status = 405L,
      headers = list(
        Allow = "GET"
      ),
      body = ""
    )
  )
})

test_that("handle_http() passes the resources to the request", {
  expect_identical(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","id":1,"method":"resources/list"}'
      ),
      new_front(
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces"
            )
          )
        )
      )
    )$body,
    '{"jsonrpc":"2.0","id":1,"result":{"resources":[{"uri":"runlog://surfaces","name":"surfaces"}]}}'
  )
})

test_that("handle_http() passes the prompts to the request", {
  expect_identical(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","id":1,"method":"prompts/list"}'
      ),
      new_front(
        prompts = list(
          review_run = list(
            fun = "review_run",
            prompt = list(
              name = "review_run"
            )
          )
        )
      )
    )$body,
    '{"jsonrpc":"2.0","id":1,"result":{"prompts":[{"name":"review_run"}]}}'
  )
})

test_that("handle_http() answers the completion requests beyond its rate limit before the workers", {
  expect_identical(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","id":1,"method":"completion/complete"}'
      ),
      new_front(
        pool = list(),
        limits = rate_limits(
          0,
          0,
          20
        )
      )
    )$body,
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"Too many completion requests: retry later."}}'
  )
})

task_registry <- list(
  totals = list(
    fun = "totals",
    tool = list(
      name = "totals",
      execution = list(
        taskSupport = "optional"
      )
    ),
    returns = "text"
  )
)

test_that("handle_http() creates the task of a tool call before the workers", {
  expect_match(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"totals","task":{}}}'
      ),
      new_front(
        registry = task_registry,
        pool = list(),
        tasks = new_task_store(
          start = function(message, call) {
            list(
              data = NULL
            )
          },
          wait = function(handle, then) {
            then()
          }
        )
      )
    )$body,
    '"status":"working"',
    fixed = TRUE
  )
})

test_that("handle_http() answers a task result it waits for with a promise", {
  tasks <- new_task_store(
    start = function(message, call) {
      list(
        data = list(
          jsonrpc = "2.0",
          id = 1,
          result = list(
            content = list(),
            isError = FALSE
          )
        )
      )
    },
    wait = wait_promise
  )
  tasks$tasks$abc <- list2env(
    list(
      id = "abc",
      modern = FALSE,
      status = "working",
      created = Sys.time(),
      updated = Sys.time(),
      ttl = 60000,
      handle = mirai::mirai(
        {
          Sys.sleep(
            1
          )
          list(
            jsonrpc = "2.0",
            id = 1,
            result = list(
              content = list(),
              isError = FALSE
            )
          )
        }
      )
    )
  )

  response <- wait_for(
    handle_http(
      http_request(
        '{"jsonrpc":"2.0","id":2,"method":"tasks/result","params":{"taskId":"abc"}}'
      ),
      new_front(
        tasks = tasks
      )
    )
  )

  expect_match(
    response$body,
    '"isError":false',
    fixed = TRUE
  )
})

test_that("handle_http() opens a session on initialize, with its id in a header", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )

  id <- start_session(
    front
  )

  expect_match(
    id,
    "^[0-9a-f]{32}$"
  )
  expect_identical(
    front$sessions[[id]]$client,
    list(
      elicitation = empty_object()
    )
  )
})

test_that("handle_http() puts the name of the replica in the session id", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    ),
    replica = "replica1"
  )

  expect_match(
    start_session(
      front
    ),
    "^replica1[.][0-9a-f]{32}$"
  )
})

test_that("handle_http() answers 404 to a session it does not know", {
  expect_identical(
    handle_http(
      http_request(
        headers = list(
          "mcp-session-id" = "nope"
        )
      )
    )$status,
    404L
  )
})

test_that("handle_http() ends a session on DELETE", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  in_session <- function(method) {
    handle_http(
      http_request(
        method = method,
        headers = list(
          "mcp-session-id" = id
        )
      ),
      front
    )$status
  }

  expect_identical(
    c(
      in_session(
        "POST"
      ),
      in_session(
        "DELETE"
      ),
      in_session(
        "POST"
      ),
      handle_http(
        http_request(
          method = "DELETE"
        ),
        front
      )$status
    ),
    c(
      200L,
      200L,
      404L,
      400L
    )
  )
})

test_that("handle_http() forgets a session idle for an hour", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  front$sessions[[id]]$seen <- Sys.time() - 3601

  expect_identical(
    handle_http(
      http_request(
        headers = list(
          "mcp-session-id" = id
        )
      ),
      front
    )$status,
    404L
  )
})

test_that("handle_http() hands the front the session and the stream of the request", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  front$sessions[[id]]$seen <- Sys.time() - 60
  seen <- NULL
  local_mocked_bindings(
    front_answer = function(
      message,
      front,
      peer
    ) {
      seen <<- mget(
        c(
          "scope",
          "client"
        ),
        peer
      )
      peer$send(
        "event"
      )
      NULL
    }
  )
  sent <- NULL
  stream <- new.env()
  stream$send <- function(message) {
    sent <<- message
  }

  handle_http(
    http_request(
      headers = list(
        "mcp-session-id" = id
      )
    ),
    front,
    stream = stream
  )

  expect_identical(
    seen,
    list(
      scope = id,
      client = list(
        elicitation = empty_object()
      )
    )
  )
  expect_identical(
    sent,
    "event"
  )
  expect_identical(
    stream$session,
    front$sessions[[id]]
  )
  expect_lt(
    as.numeric(
      difftime(
        Sys.time(),
        front$sessions[[id]]$seen,
        units = "secs"
      )
    ),
    5
  )
})

test_that("handle_http() hands a GET with Last-Event-ID the stream of the session it resumes", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  stream <- new.env()
  front$sessions[[id]]$streams[["0123456789abcdef"]] <- stream
  resume <- function(last, session = id) {
    handle_http(
      http_request(
        "",
        method = "GET",
        headers = list(
          "mcp-session-id" = session,
          "last-event-id" = last
        )
      ),
      front
    )
  }

  expect_identical(
    resume(
      "0123456789abcdef-3"
    ),
    list(
      stream = stream,
      after = 3
    )
  )
  expect_identical(
    c(
      resume(
        "fedcba9876543210-3"
      )$status,
      resume(
        "0123456789abcdef"
      )$status,
      resume(
        "0123456789abcdef-3",
        NULL
      )$status,
      resume(
        "0123456789abcdef-3",
        "nope"
      )$status
    ),
    c(
      400L,
      400L,
      405L,
      404L
    )
  )
})

test_that("handle_http() keeps the log level for the session", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  body <- '{"jsonrpc":"2.0","id":2,"method":"logging/setLevel","params":{"level":"error"}}'

  in_session <- handle_http(
    http_request(
      body,
      headers = list(
        "mcp-session-id" = id
      )
    ),
    front
  )
  without <- handle_http(
    http_request(
      body
    ),
    front
  )

  expect_identical(
    in_session$body,
    '{"jsonrpc":"2.0","id":2,"result":{}}'
  )
  expect_identical(
    front$sessions[[id]]$level,
    "error"
  )
  expect_match(
    without$body,
    '"code":-32603',
    fixed = TRUE
  )
})

test_that("handle_http() checks that the Mcp-Name of a 2026-07-28 task request is its task ID", {
  for (method in c(
    "tasks/get",
    "tasks/update",
    "tasks/cancel"
  )) {
    error_code <- function(name) {
      jsonlite::fromJSON(
        handle_http(
          http_request(
            modern_request(
              method,
              '"taskId":"runlog-task",',
              tasks_meta
            ),
            headers = modern_headers(
              method,
              name
            )
          ),
          new_front(
            tasks = new_task_store(
              identity,
              identity
            )
          )
        )$body
      )$error$code
    }

    expect_identical(
      error_code(
        "runlog-task"
      ),
      -32602L
    )
    expect_identical(
      error_code(
        "other-task"
      ),
      -32020L
    )
  }
})

test_that("handle_http() keeps the stream of a 2026-07-28 subscriptions/listen open after its acknowledgement", {
  sent <- list()

  reply <- handle_http(
    http_request(
      modern_request(
        "subscriptions/listen",
        '"notifications":{},'
      ),
      headers = modern_headers(
        "subscriptions/listen"
      )
    ),
    new_front(
      runlog_server
    ),
    stream = list(
      send = function(message) {
        sent[[length(sent) + 1]] <<- message
      }
    )
  )

  expect_true(
    promises::is.promise(
      reply
    )
  )
  expect_identical(
    as.character(
      json_line(
        sent
      )
    ),
    '[{"jsonrpc":"2.0","method":"notifications/subscriptions/acknowledged","params":{"notifications":{},"_meta":{"io.modelcontextprotocol/subscriptionId":1}}}]'
  )
})

test_that("handle_http() ends a 2026-07-28 subscription whose stream the client closed", {
  front <- new_front(
    runlog_server
  )
  stream <- new_stream(
    fake_conn()
  )
  reply <- handle_http(
    http_request(
      modern_request(
        "subscriptions/listen",
        '"notifications":{},'
      ),
      headers = modern_headers(
        "subscriptions/listen"
      )
    ),
    front,
    stream = stream
  )

  expect_message(
    stream$on_lost(),
    "Request 1 cancelled: the client closed its stream"
  )
  expect_length(
    front$listeners,
    0
  )
  expect_identical(
    wait_for(
      reply
    )$status,
    200L
  )
})

test_that("handle_http() keeps at most 1024 sessions, and ends the one seen least recently", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  front$sessions <- stats::setNames(
    lapply(
      seq_len(
        1024
      ),
      function(i) {
        list2env(
          list(
            seen = Sys.time() - 2000 + i
          )
        )
      }
    ),
    paste0(
      "s",
      seq_len(
        1024
      )
    )
  )

  id <- start_session(
    front
  )

  expect_length(
    front$sessions,
    1024
  )
  expect_identical(
    c(
      "s1",
      "s2",
      id
    ) %in%
      names(
        front$sessions
      ),
    c(
      FALSE,
      TRUE,
      TRUE
    )
  )
})

test_that("handle_http() refuses a POST on /mcp whose body is not declared as JSON", {
  request <- http_request()

  for (type in list(
    NULL,
    "text/plain"
  )) {
    request$headers[["content-type"]] <- type
    expect_identical(
      handle_http(
        request
      )$status,
      415L
    )
  }
  request$headers[["content-type"]] <- "Application/JSON; charset=utf-8"
  expect_identical(
    handle_http(
      request
    )$status,
    200L
  )
})

test_that("handle_http() closes the stream of a session that ends, and stops its calls", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  ended <- function(
    end
  ) {
    id <- start_session(
      front
    )
    conn <- fake_conn()
    stream <- new_stream(
      conn
    )
    listen(
      stream,
      front$sessions[[id]]
    )
    stopped <- 0
    front$calls <- list(
      mine = list2env(
        list(
          scope = id,
          id = 1,
          cancel = function() {
            stopped <<- stopped + 1
          }
        )
      ),
      task = list2env(
        list(
          scope = id,
          task = "t1"
        )
      ),
      other = list2env(
        list(
          scope = "another session"
        )
      )
    )
    expect_message(
      end(
        id
      ),
      "Request 1 cancelled: its session ended",
      fixed = TRUE
    )
    list(
      closed = conn$closed && stream$closed,
      stopped = stopped,
      kept = !is.null(
        front$sessions[[id]]
      )
    )
  }
  gone <- list(
    closed = TRUE,
    stopped = 1,
    kept = FALSE
  )

  expect_identical(
    ended(
      function(id) {
        handle_http(
          http_request(
            "",
            method = "DELETE",
            headers = list(
              "mcp-session-id" = id
            )
          ),
          front
        )
      }
    ),
    gone
  )
  expect_identical(
    ended(
      function(id) {
        front$sessions[[id]]$seen <- Sys.time() - 3601
        handle_http(
          http_request(),
          front
        )
      }
    ),
    gone
  )
})
