test_that("front_respond() answers in the front when there are no workers", {
  expect_identical(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"ping"}',
      new_front()
    ),
    '{"jsonrpc":"2.0","id":1,"result":{}}'
  )
})

test_that("front_respond() answers -32603 to a request whose handling fails, and logs the error", {
  local_mocked_bindings(
    dispatch = function(...) {
      stop(
        "boom"
      )
    }
  )

  expect_message(
    response <- front_text(
      '{"jsonrpc":"2.0","id":1,"method":"ping"}',
      new_front()
    ),
    "boom"
  )
  expect_identical(
    response,
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"Internal error"}}'
  )
})

test_that("front_respond() answers nothing to a notification whose handling fails", {
  local_mocked_bindings(
    dispatch = function(...) {
      stop(
        "boom"
      )
    }
  )

  expect_message(
    response <- front_respond(
      '{"jsonrpc":"2.0","method":"notifications/initialized"}',
      new_front()
    ),
    "boom"
  )
  expect_null(
    response
  )
})

test_that("front_respond() answers with the id of the request, digit for digit, and refuses an id it cannot keep", {
  answer <- function(id) {
    front_text(
      paste0(
        '{"jsonrpc":"2.0","id":',
        id,
        ',"method":"ping"}'
      ),
      new_front()
    )
  }

  expect_no_warning(
    answers <- vapply(
      c(
        "1700000000000001",
        "-9007199254740991",
        "9007199254740993",
        "1e100"
      ),
      answer,
      "",
      USE.NAMES = FALSE
    )
  )
  expect_identical(
    answers,
    c(
      '{"jsonrpc":"2.0","id":1700000000000001,"result":{}}',
      '{"jsonrpc":"2.0","id":-9007199254740991,"result":{}}',
      '{"jsonrpc":"2.0","id":null,"error":{"code":-32600,"message":"Invalid Request"}}',
      '{"jsonrpc":"2.0","id":null,"error":{"code":-32600,"message":"Invalid Request"}}'
    )
  )
})

test_that("json_line() writes a whole id with all its digits, and leaves the other values as they are", {
  expect_identical(
    as.character(
      c(
        json_line(
          list(
            id = 1700000000000001
          )
        ),
        json_line(
          list(
            id = 2.5
          )
        ),
        json_line(
          list(
            id = "1"
          )
        )
      )
    ),
    c(
      '{"id":1700000000000001}',
      '{"id":2.5}',
      '{"id":"1"}'
    )
  )
})

test_that("front_respond() answers -32600 to an object that is not a JSON-RPC 2.0 message", {
  answer <- function(text) {
    front_text(
      text,
      new_front()
    )
  }
  invalid <- function(id) {
    paste0(
      '{"jsonrpc":"2.0","id":',
      id,
      ',"error":{"code":-32600,"message":"Invalid Request"}}'
    )
  }

  expect_identical(
    vapply(
      c(
        "{}",
        '{"jsonrpc":"2.0","id":null,"method":"ping"}',
        '{"jsonrpc":"2.0","id":true,"method":"ping"}',
        '{"jsonrpc":"2.0","id":{},"method":"ping"}',
        '{"jsonrpc":"2.0","id":[1],"method":"ping"}',
        '{"jsonrpc":"2.0","id":1.5,"method":"ping"}',
        '{"jsonrpc":"2.0","result":{}}'
      ),
      answer,
      "",
      USE.NAMES = FALSE
    ),
    rep(
      invalid(
        "null"
      ),
      7
    )
  )
  expect_identical(
    vapply(
      c(
        '{"id":1,"method":"ping"}',
        '{"jsonrpc":"1.0","id":1,"method":"ping"}',
        '{"jsonrpc":"2.0","id":1}',
        '{"jsonrpc":"2.0","id":1,"method":7}'
      ),
      answer,
      "",
      USE.NAMES = FALSE
    ),
    rep(
      invalid(
        "1"
      ),
      4
    )
  )
  expect_identical(
    answer(
      '{"jsonrpc":"2.0","id":"a","method":"ping"}'
    ),
    '{"jsonrpc":"2.0","id":"a","result":{}}'
  )
})

test_that("read_message() gives the message of a text, decoded", {
  message <- list(
    jsonrpc = "2.0",
    id = 1L,
    method = "tools/call",
    params = list(
      name = "echo"
    )
  )

  expect_identical(
    read_message(
      as.character(
        json_line(
          message
        )
      )
    ),
    list(
      message = message
    )
  )
  for (params in c("{}", "[]", "null")) {
    expect_identical(
      read_message(
        paste0(
          '{"jsonrpc":"2.0","id":1,"method":"ping","params":',
          params,
          "}"
        )
      )$message$method,
      "ping"
    )
  }
})

test_that("read_message() refuses what is not a JSON-RPC message whose params are an object", {
  refusal <- function(text) {
    read <- read_message(
      text
    )
    expect_null(
      read$message
    )
    c(
      read$refusal["id"],
      read$refusal$error
    )
  }
  refused <- function(
    id,
    code,
    message
  ) {
    list(
      id = id,
      code = code,
      message = message
    )
  }

  expect_identical(
    refusal(
      "not json"
    ),
    refused(
      NULL,
      -32700,
      "Parse error"
    )
  )
  for (text in c(
    "1",
    '"ping"',
    "null",
    '[{"jsonrpc":"2.0","id":1,"method":"ping"}]'
  )) {
    expect_identical(
      refusal(
        text
      ),
      refused(
        NULL,
        -32600,
        "Invalid Request"
      )
    )
  }
  for (params in c('"abc"', "5", "true", "[1]")) {
    expect_identical(
      refusal(
        paste0(
          '{"jsonrpc":"2.0","id":7,"method":"ping","params":',
          params,
          "}"
        )
      ),
      refused(
        7L,
        -32602,
        "Invalid params"
      )
    )
  }
})

test_that("front_respond() answers nothing to a notification whose params are not an object", {
  expect_null(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":"abc"}',
      new_front()
    )
  )
})

test_that("front_respond() hands the decoded message to the workers", {
  given <- NULL
  local_mocked_bindings(
    in_worker = function(
      message,
      ...
    ) {
      given <<- message
      mirai::mirai(
        NULL
      )
    }
  )

  front_respond(
    '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"echo"}}',
    new_front(
      pool = new_pool(
        "runlog",
        1,
        60,
        0
      )
    )
  )

  expect_identical(
    given,
    list(
      jsonrpc = "2.0",
      id = 1L,
      method = "tools/call",
      params = list(
        name = "echo"
      )
    )
  )
})

test_that("front_respond() hands the calls that run package code to the workers", {
  pool <- new_pool(
    "runlog",
    1,
    60,
    0
  )
  pool$in_flight <- 1

  expect_identical(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"resources/read","params":{"uri":"runlog://surfaces"}}',
      new_front(
        pool = pool
      )
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"The server is busy: retry later."}}'
  )
})

test_that("package_front() names its sessions and tasks after the replica", {
  local_dev_package()
  front <- package_front(
    "runlog",
    4,
    60,
    8,
    10,
    10,
    8,
    20,
    replica = "replica1"
  )

  expect_identical(
    c(
      front$replica,
      front$tasks$replica
    ),
    c(
      "replica1",
      "replica1"
    )
  )
})

test_that("package_front() serves the tools, resources and prompts of the package", {
  local_dev_package()
  front <- package_front(
    "runlog",
    4,
    60,
    8,
    10,
    10,
    8,
    20
  )

  expect_match(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"resources/list"}',
      front
    ),
    '"uri":"runlog://surfaces"',
    fixed = TRUE
  )
  expect_match(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"prompts/list"}',
      front
    ),
    '"name":"review_run"',
    fixed = TRUE
  )
  expect_match(
    front_text(
      '{"jsonrpc":"2.0","id":1,"method":"tools/list"}',
      front
    ),
    '"name":"echo"',
    fixed = TRUE
  )
  expect_identical(
    front$server,
    server_identity(
      "runlog"
    )
  )
  expect_identical(
    mget(
      c(
        "package",
        "workers",
        "timeout",
        "queue"
      ),
      front$pool
    ),
    list(
      package = "runlog",
      workers = 4,
      timeout = 60,
      queue = 8
    )
  )
})

test_that("package_front() limits completions, tool calls and task requests to their rates", {
  local_dev_package()
  front <- package_front(
    "runlog",
    4,
    60,
    8,
    0,
    0,
    8,
    0
  )

  expect_identical(
    c(
      front_text(
        '{"jsonrpc":"2.0","id":1,"method":"completion/complete"}',
        front
      ),
      front_text(
        '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"echo"}}',
        front
      ),
      front_text(
        '{"jsonrpc":"2.0","id":1,"method":"tasks/get","params":{"taskId":"nope"}}',
        front
      )
    ),
    c(
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"Too many completion requests: retry later."}}',
      '{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"Too many tool calls: retry later."}],"isError":true}}',
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"Too many task requests: retry later."}}'
    )
  )
})

test_that("front_respond() limits the requests of each session on their own", {
  pool <- new_pool(
    "runlog",
    1,
    60,
    0
  )
  pool$in_flight <- 1
  front <- new_front(
    pool = pool,
    limits = rate_limits(
      10,
      1,
      1
    )
  )
  answer <- function(
    request,
    session
  ) {
    as.character(
      json_line(
        front_respond(
          paste0(
            '{"jsonrpc":"2.0","id":1,',
            request,
            "}"
          ),
          front,
          new_peer(
            session
          )
        )
      )
    )
  }
  call <- '"method":"tools/call","params":{"name":"echo"}'
  get <- '"method":"tasks/get","params":{"taskId":"nope"}'
  busy <- '{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"The server is busy: retry later."}],"isError":true}}'
  too_many <- '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"Too many task requests: retry later."}}'

  expect_identical(
    c(
      answer(
        call,
        "a"
      ),
      answer(
        call,
        "a"
      ),
      answer(
        call,
        "b"
      )
    ),
    c(
      busy,
      '{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"Too many tool calls: retry later."}],"isError":true}}',
      busy
    )
  )
  first <- answer(
    get,
    "a"
  )
  expect_identical(
    c(
      answer(
        get,
        "a"
      ),
      answer(
        get,
        "b"
      )
    ),
    c(
      too_many,
      first
    )
  )
  expect_false(
    identical(
      first,
      too_many
    )
  )
})

test_that("package_front() runs the tasks of the package in its pool", {
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Totals",
        "#'",
        "#' Totals of the log.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "#' @mcpTask optional",
        "totals <- function() {",
        "  \"12 runs\"",
        "}"
      )
    )
  )
  started <- NULL
  local_mocked_bindings(
    in_worker = function(
      message,
      package,
      server,
      timeout,
      call
    ) {
      started <<- list(
        package = package,
        server = server$name,
        timeout = timeout
      )
      mirai::mirai(
        Sys.sleep(
          0.5
        )
      )
    }
  )
  front <- package_front(
    "runlog",
    4,
    60,
    8,
    10,
    10,
    2,
    20
  )

  created <- front_text(
    '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"totals","task":{}}}',
    front
  )

  expect_match(
    created,
    '"status":"working"',
    fixed = TRUE
  )
  expect_identical(
    c(
      started,
      list(
        in_flight = front$pool$in_flight,
        running = front$tasks$running
      )
    ),
    list(
      package = "runlog",
      server = "runlog",
      timeout = NULL,
      in_flight = 1,
      running = 2
    )
  )
})

test_that("front_respond() keeps the capabilities the client declares at initialize", {
  peer <- new_peer()

  front_respond(
    '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"capabilities":{"elicitation":{"form":{}}}}}',
    new_front(
      server = list(
        name = "runlog",
        version = "1"
      )
    ),
    peer
  )

  expect_identical(
    mget(
      c(
        "client",
        "initialized"
      ),
      peer
    ),
    list(
      client = list(
        elicitation = list(
          form = empty_object()
        )
      ),
      initialized = TRUE
    )
  )
})

test_that("new_peer() drops what it sends, unless told where to send it", {
  expect_null(
    new_peer()$send(
      list(
        jsonrpc = "2.0",
        method = "notifications/progress"
      )
    )
  )
})

test_that("package_front() says so when the package serves nothing", {
  local_dev_package(
    local_tool_package(
      tools = "runs <- function() NULL"
    )
  )

  expect_message(
    package_front(
      "runlog",
      1,
      60,
      8,
      10,
      10,
      1,
      20
    ),
    "`runlog` serves no tool, resource or prompt: run `devtools::document()` to write its registry.",
    fixed = TRUE
  )
})
