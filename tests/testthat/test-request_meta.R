test_that("front_respond() answers server/discover with the versions, the capabilities and the identity of the server", {
  expect_identical(
    front_text(
      modern_request(
        "server/discover"
      ),
      new_front(
        runlog_server
      )
    ),
    paste0(
      '{"jsonrpc":"2.0","id":1,"result":{"supportedVersions":["2026-07-28","2025-11-25"],',
      '"capabilities":{"tools":{},"resources":{"subscribe":true},"prompts":{},"completions":{},"logging":{},',
      '"extensions":{"io.modelcontextprotocol/tasks":{}}},',
      '"instructions":"Answers about runs.","ttlMs":3600000,"cacheScope":"public",',
      '"resultType":"complete",',
      identity_meta,
      "}}"
    )
  )
})

test_that("front_respond() marks a 2026-07-28 result complete with the identity of the server, and leaves a 2025-11-25 one as it was", {
  front <- new_front(
    runlog_server
  )

  expect_identical(
    front_text(
      modern_request(
        "tools/list"
      ),
      front
    ),
    paste0(
      '{"jsonrpc":"2.0","id":1,"result":{"tools":[],"ttlMs":3600000,"cacheScope":"public","resultType":"complete",',
      identity_meta,
      "}}"
    )
  )
  expect_identical(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"tools/list"}',
      front
    ),
    '{"jsonrpc":"2.0","id":1,"result":{"tools":[]}}'
  )
})

test_that("front_respond() lets clients keep the lists an hour for everyone, and a resource read not at all, for its caller only", {
  envir <- new.env()
  envir$latest <- function() {
    "Latest runs"
  }
  front <- in_process_front(
    runlog_server,
    envir = envir,
    resources = list(
      "runlog://latest" = list(
        fun = "latest",
        returns = "text",
        resource = list(
          uri = "runlog://latest",
          name = "latest"
        )
      )
    )
  )
  hints <- function(method, params = "") {
    answered(
      modern_request(
        method,
        params
      ),
      front
    )$result[c(
      "ttlMs",
      "cacheScope"
    )]
  }

  for (method in c(
    "prompts/list",
    "resources/list",
    "resources/templates/list"
  )) {
    expect_identical(
      hints(
        method
      ),
      list(
        ttlMs = 3600000L,
        cacheScope = "public"
      )
    )
  }
  expect_identical(
    hints(
      "resources/read",
      '"uri":"runlog://latest",'
    ),
    list(
      ttlMs = 0L,
      cacheScope = "private"
    )
  )
})

test_that("front_respond() refuses a 2026-07-28 request with another version, without client capabilities or with an unknown log level", {
  front <- new_front(
    runlog_server
  )

  expect_identical(
    front_text(
      modern_request(
        "tools/list",
        meta = '"io.modelcontextprotocol/protocolVersion":"2027-01-01","io.modelcontextprotocol/clientCapabilities":{}'
      ),
      front
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32022,"message":"Unsupported protocol version","data":{"supported":["2026-07-28","2025-11-25"],"requested":"2027-01-01"}}}'
  )
  expect_identical(
    front_text(
      modern_request(
        "tools/list",
        meta = '"io.modelcontextprotocol/protocolVersion":"2026-07-28"'
      ),
      front
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The request has no io.modelcontextprotocol/clientCapabilities in its _meta."}}'
  )
  expect_identical(
    front_text(
      modern_request(
        "tools/list",
        meta = '"io.modelcontextprotocol/protocolVersion":"2026-07-28","io.modelcontextprotocol/clientCapabilities":[]'
      ),
      front
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The request has no io.modelcontextprotocol/clientCapabilities in its _meta."}}'
  )
  expect_identical(
    front_text(
      modern_request(
        "tools/list",
        meta = paste0(
          modern_meta,
          ',"io.modelcontextprotocol/logLevel":"loud"'
        )
      ),
      front
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The log level must be one of debug, info, notice, warning, error, critical, alert, emergency."}}'
  )
})

test_that("front_respond() answers -32602 to a 2026-07-28 read of a resource it does not have", {
  expect_identical(
    front_text(
      modern_request(
        "resources/read",
        '"uri":"runlog://nothing",'
      ),
      in_process_front(
        runlog_server
      )
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"Resource not found: runlog://nothing","data":{"uri":"runlog://nothing"}}}'
  )
})

test_that("front_respond() serves a request that says 2025-11-25 in its _meta as a 2025-11-25 one", {
  expect_identical(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"ping","params":{"_meta":{"io.modelcontextprotocol/protocolVersion":"2025-11-25"}}}',
      new_front()
    ),
    '{"jsonrpc":"2.0","id":1,"result":{}}'
  )
})

test_that("front_respond() does not know the 2025-11-25 methods that 2026-07-28 removed", {
  for (method in c(
    "initialize",
    "ping",
    "logging/setLevel",
    "resources/subscribe",
    "resources/unsubscribe",
    "tasks/result",
    "tasks/list"
  )) {
    expect_identical(
      front_text(
        modern_request(
          method
        ),
        new_front(
          runlog_server,
          tasks = new_task_store(
            identity,
            identity
          )
        )
      ),
      paste0(
        '{"jsonrpc":"2.0","id":1,"error":{"code":-32601,"message":"Method not found: ',
        method,
        '"}}'
      )
    )
  }
})

test_that("a 2026-07-28 call gets the logs at the level it asks for, and none without one", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Laps",
        "#'",
        "#' Counts the laps of a run, and logs what it read.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "count_laps <- function() {",
        "  mordew::log_message(\"Reading the laps.\", \"debug\")",
        "  mordew::log_message(\"Slow disk.\", \"warning\")",
        "  Sys.sleep(0.2)",
        "  \"2 laps\"",
        "}"
      )
    )
  )
  local_workers(
    1,
    "runlog"
  )
  front <- package_front(
    "runlog",
    1,
    60,
    0,
    10,
    10,
    8,
    20
  )
  withr::defer(
    close(
      front$channel$socket
    )
  )
  sent <- list()
  call_laps <- function(meta) {
    wait_for(
      front_respond(
        modern_request(
          "tools/call",
          '"name":"count_laps",',
          meta
        ),
        front,
        new_peer(
          "stdio",
          send = function(message) {
            sent[[length(sent) + 1]] <<- message$params$level
          }
        )
      )
    )
  }

  response <- call_laps(
    paste0(
      modern_meta,
      ',"io.modelcontextprotocol/logLevel":"warning"'
    )
  )
  call_laps(
    modern_meta
  )

  expect_identical(
    sent,
    list(
      "warning"
    )
  )
  expect_identical(
    response$result$resultType,
    "complete"
  )
})

test_that("front_respond() asks a 2026-07-28 client for the web page a read needs, without cache hints", {
  local_mocked_bindings(
    page_id = function() "page-runlog-key"
  )
  expect_identical(
    front_text(
      modern_request(
        "resources/read",
        '"uri":"runlog://key",',
        url_meta
      ),
      url_front()
    ),
    paste0(
      '{"jsonrpc":"2.0","id":1,"result":{"resultType":"input_required",',
      '"inputRequests":{"page-runlog-key":{"method":"elicitation/create","params":',
      '{"mode":"url","message":"Give runlog your API key.","url":"https://runlog.example/key?elicitationId=page-runlog-key"}}},',
      identity_meta,
      "}}"
    )
  )
})

test_that("front_respond() sees the decline of a page named after its replica", {
  expect_match(
    front_text(
      modern_request(
        "resources/read",
        '"uri":"runlog://key","inputResponses":{"replica1.page-0123456789abcdef":{"action":"decline"}},',
        url_meta
      ),
      url_front()
    ),
    "The user did not open the web page this request needs.",
    fixed = TRUE
  )
})

test_that("front_respond() answers -32021 to a 2026-07-28 client that cannot open the page, and an error once the user declined it", {
  front <- url_front()

  expect_identical(
    front_text(
      modern_request(
        "resources/read",
        '"uri":"runlog://key",'
      ),
      front
    ),
    paste0(
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32021,',
      '"message":"This request needs the url mode of elicitation, which the client did not declare.",',
      '"data":{"requiredCapabilities":{"elicitation":{"url":{}}}}}}'
    )
  )
  for (action in c(
    "decline",
    "cancel"
  )) {
    expect_identical(
      front_text(
        modern_request(
          "resources/read",
          paste0(
            '"uri":"runlog://key","inputResponses":{"page-0123456789abcdef":{"action":"',
            action,
            '"}},'
          ),
          url_meta
        ),
        front
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"The user did not open the web page this request needs."}}'
    )
  }
  expect_identical(
    answered(
      modern_request(
        "resources/read",
        '"uri":"runlog://key","inputResponses":{"year":{"action":"decline"}},',
        url_meta
      ),
      front
    )$result$resultType,
    "input_required"
  )
})

test_that("front_respond() does not ask for a web page in a 2026-07-28 completion", {
  expect_identical(
    front_text(
      modern_request(
        "completion/complete",
        '"ref":{"type":"ref/resource","uri":"runlog://runs/{year}"},"argument":{"name":"year","value":"20"},',
        url_meta
      ),
      url_front()
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"A completion cannot ask the user to open a web page."}}'
  )
})

test_that("front_respond() refuses 2026-07-28 inputResponses that are not an object of results", {
  for (responses in c(
    '"yes"',
    "[]",
    '{"runlog-key":"yes"}'
  )) {
    expect_identical(
      front_text(
        modern_request(
          "tools/list",
          paste0(
            '"inputResponses":',
            responses,
            ","
          )
        ),
        new_front(
          runlog_server
        )
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"The inputResponses of the request must be an object of results."}}'
    )
  }
})

test_that("server/discover and initialize send the whole identity of the server, the other results its name and version", {
  front <- new_front(
    c(
      runlog_server,
      list(
        title = "Runlog",
        websiteUrl = "https://runlog.example"
      )
    )
  )
  identity <- list(
    name = "runlog",
    version = "0.1.0",
    instructions = NULL,
    title = "Runlog",
    websiteUrl = "https://runlog.example"
  )[-3]

  expect_identical(
    list(
      front_respond(
        modern_request(
          "server/discover"
        ),
        front
      )$result[["_meta"]][["io.modelcontextprotocol/serverInfo"]],
      front_respond(
        modern_request(
          "tools/list"
        ),
        front
      )$result[["_meta"]][["io.modelcontextprotocol/serverInfo"]],
      front_respond(
        '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"c","version":"1"}}}',
        front
      )$result$serverInfo
    ),
    list(
      identity,
      identity[c(
        "name",
        "version"
      )],
      identity
    )
  )
})
