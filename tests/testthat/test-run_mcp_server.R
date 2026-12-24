test_that("run_mcp_server() serves the tools of an installed package", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  dir.create(
    file.path(
      path,
      "R"
    ),
    showWarnings = FALSE
  )
  writeLines(
    c(
      'mordew_registry <- list(echo = list(fun = "echo"))',
      'mordew_resources <- list("runlog://surfaces" = list(fun = "surfaces"))',
      'mordew_prompts <- list(review_run = list(fun = "review_run"))'
    ),
    file.path(
      path,
      "R",
      "mordew_registry.R"
    )
  )
  local_install(
    path
  )
  withr::defer(
    unloadNamespace(
      "runlog"
    )
  )
  started <- NULL
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      started <<- list(
        workers = workers,
        package = package
      )
    },
    serve_stdio = function(
      input,
      write,
      front
    ) {
      list(
        write = write,
        front = front
      )
    }
  )

  served <- run_mcp_server(
    "runlog"
  )
  front <- served$front

  expect_identical(
    started,
    list(
      workers = 1,
      package = "runlog"
    )
  )
  expect_identical(
    served$write,
    nanonext::write_stdout
  )
  expect_equal(
    front$server,
    server_identity(
      "runlog"
    )
  )
  expect_equal(
    front$registry,
    list(
      echo = list(
        fun = "echo"
      )
    )
  )
  expect_equal(
    front$resources,
    list(
      "runlog://surfaces" = list(
        fun = "surfaces"
      )
    )
  )
  expect_equal(
    front$prompts,
    list(
      review_run = list(
        fun = "review_run"
      )
    )
  )
  expect_identical(
    lapply(
      front$limits,
      `[[`,
      "per_second"
    ),
    list(
      "completion/complete" = 10,
      "tools/call" = 10,
      "tasks/get" = 20,
      "tasks/result" = 20,
      "tasks/cancel" = 20,
      "tasks/update" = 20
    )
  )
  expect_identical(
    c(
      front$tasks$running,
      front$pool$workers,
      front$pool$timeout,
      front$pool$queue
    ),
    c(
      1,
      1,
      60,
      8
    )
  )
})

local_http_mocks <- function(
  serve_http,
  env = parent.frame()
) {
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      NULL
    },
    package_front = function(
      package,
      workers,
      timeout,
      queue,
      completions,
      tool_calls,
      tasks,
      task_requests,
      key,
      replica
    ) {
      front <- list(
        package = package,
        workers = workers,
        timeout = timeout,
        queue = queue,
        completions = completions,
        tool_calls = tool_calls,
        tasks = tasks,
        task_requests = task_requests
      )
      front$replica <- replica
      front
    },
    serve_http = serve_http,
    .env = env
  )
}

test_that("run_mcp_server() serves the tools over HTTP on a local port by default", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      list(
        host = host,
        port = port,
        front = front,
        token = token
      )
    }
  )
  withr::local_envvar(
    MORDEW_TOKEN = NA
  )

  expect_identical(
    run_mcp_server(
      "mordew",
      transport = "http"
    ),
    list(
      host = "127.0.0.1",
      port = 8000,
      front = list(
        package = "mordew",
        workers = 4,
        timeout = 60,
        queue = 8,
        completions = 10,
        tool_calls = 10,
        tasks = 3,
        task_requests = 20
      ),
      token = NULL
    )
  )
})

test_that("run_mcp_server() takes the name of the replica from MORDEW_REPLICA", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      front$replica
    }
  )
  serve <- function(name) {
    withr::local_envvar(
      MORDEW_REPLICA = name
    )
    run_mcp_server(
      "mordew",
      transport = "http"
    )
  }

  expect_identical(
    serve(
      "replica-1_a"
    ),
    "replica-1_a"
  )
  expect_null(
    serve(
      ""
    )
  )
})

test_that("run_mcp_server() gives its workers the name of the replica, and puts the environment back", {
  seen <- NULL
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      NULL
    }
  )
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      seen <<- Sys.getenv(
        "MORDEW_REPLICA"
      )
    }
  )
  withr::local_envvar(
    MORDEW_REPLICA = NA
  )

  run_mcp_server(
    "mordew",
    transport = "http",
    replica = "replica1"
  )

  expect_identical(
    seen,
    "replica1"
  )
  expect_identical(
    Sys.getenv(
      "MORDEW_REPLICA",
      NA
    ),
    NA_character_
  )
})

test_that("run_mcp_server() stops on a replica name an identifier cannot carry", {
  for (name in list("a.b", "a b", "\u00e9", c("a", "b"), 1)) {
    expect_error(
      run_mcp_server(
        "mordew",
        replica = name
      ),
      "`replica` must be a name of letters, digits, `-` and `_`.",
      fixed = TRUE
    )
  }
})

test_that("run_mcp_server() takes the token from MORDEW_TOKEN", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      token
    }
  )
  withr::local_envvar(
    MORDEW_TOKEN = "s3cret"
  )

  expect_identical(
    run_mcp_server(
      "mordew",
      transport = "http"
    ),
    "s3cret"
  )
})

test_that("run_mcp_server() starts its workers without MORDEW_TOKEN, and puts it back when it ends", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      token
    }
  )
  seen <- "not started"
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      seen <<- Sys.getenv(
        "MORDEW_TOKEN",
        NA
      )
    }
  )
  withr::local_envvar(
    MORDEW_TOKEN = "s3cret"
  )

  expect_identical(
    run_mcp_server(
      "mordew",
      transport = "http"
    ),
    "s3cret"
  )
  expect_identical(
    c(
      seen,
      Sys.getenv(
        "MORDEW_TOKEN"
      )
    ),
    c(
      NA,
      "s3cret"
    )
  )
})

test_that("run_mcp_server() starts its workers without MORDEW_STATE_KEY, gives the key to the front, and puts it back when it ends", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      front
    }
  )
  seen <- "not started"
  local_mocked_bindings(
    package_front = function(
      package,
      ...,
      key
    ) {
      key
    },
    start_workers = function(
      workers,
      package
    ) {
      seen <<- Sys.getenv(
        "MORDEW_STATE_KEY",
        NA
      )
    }
  )
  withr::local_envvar(
    MORDEW_STATE_KEY = "state-secret"
  )

  expect_identical(
    run_mcp_server(
      "mordew",
      transport = "http"
    ),
    "state-secret"
  )
  expect_identical(
    c(
      seen,
      Sys.getenv(
        "MORDEW_STATE_KEY"
      )
    ),
    c(
      NA,
      "state-secret"
    )
  )
})

test_that("run_mcp_server() puts R_LIBS back when it ends, whether it was set or not", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      Sys.getenv(
        "R_LIBS"
      )
    }
  )
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      Sys.setenv(
        R_LIBS = "/libs/of/the/front"
      )
    }
  )
  served_then_left <- function(
    before
  ) {
    withr::local_envvar(
      R_LIBS = before
    )
    served <- run_mcp_server(
      "mordew",
      transport = "http"
    )
    c(
      served,
      Sys.getenv(
        "R_LIBS",
        NA
      )
    )
  }

  expect_identical(
    served_then_left(
      "/libs/before"
    ),
    c(
      "/libs/of/the/front",
      "/libs/before"
    )
  )
  expect_identical(
    served_then_left(
      NA
    ),
    c(
      "/libs/of/the/front",
      NA
    )
  )
})

test_that("run_mcp_server() serves without a token when token is NULL", {
  local_http_mocks(
    function(
      host,
      port,
      front,
      token
    ) {
      token
    }
  )
  withr::local_envvar(
    MORDEW_TOKEN = "s3cret"
  )

  expect_null(
    run_mcp_server(
      "mordew",
      transport = "http",
      token = NULL
    )
  )
})

test_that("run_mcp_server() warns when it serves beyond this machine without a token", {
  local_http_mocks(
    function(
      ...
    ) {
      "served"
    }
  )
  withr::local_envvar(
    MORDEW_TOKEN = NA
  )

  expect_message(
    served <- run_mcp_server(
      "mordew",
      transport = "http",
      host = "0.0.0.0"
    ),
    "Serving on 0.0.0.0 without a token",
    fixed = TRUE
  )
  expect_identical(
    served,
    "served"
  )
})

test_that("a generated package serves its tools to a client over stdio", {
  skip_on_cran()
  skip_if_not_installed(
    "processx"
  )
  local_install(
    local_tool_package()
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
      "-e",
      paste0(
        ".libPaths(",
        paste(
          deparse(
            .libPaths()
          ),
          collapse = ""
        ),
        "); runlog::run_mcp_server()"
      )
    )
  )
  withr::defer(
    client_stop(
      client
    )
  )

  expect_equal(
    client$server$serverInfo$name,
    "runlog"
  )
  expect_equal(
    client_request(
      client,
      "tools/list"
    )$result$tools[[1]]$name,
    "echo"
  )
  expect_equal(
    client_request(
      client,
      "tools/call",
      list(
        name = "echo",
        arguments = list(
          text = "trail"
        )
      )
    )$result$content[[1]]$text,
    "trail"
  )
  expect_equal(
    client_request(
      client,
      "resources/read",
      list(
        uri = "runlog://surfaces"
      )
    )$result$contents[[1]]$text,
    "road, trail, track"
  )
})

test_that("a generated package serves its tools to a client over HTTP", {
  skip_on_cran()
  skip_if_not_installed(
    "processx"
  )
  skip_if_not_installed(
    "curl"
  )
  local_install(
    local_tool_package(
      tools = c(
        eval(
          formals(
            local_tool_package
          )$tools
        ),
        "",
        "#' Laps",
        "#'",
        "#' Counts the laps of a run, telling how far it got.",
        "#'",
        "#' @mcpTool",
        "#' @mcpTask optional",
        "#' @mcpReturns text",
        "count_laps <- function() {",
        "  mordew::report_progress(1, 2)",
        "  Sys.sleep(0.2)",
        "  \"2 laps\"",
        "}",
        "",
        "#' Add a surface",
        "#'",
        "#' Adds a surface a run can be on.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "add_surface <- function() {",
        "  mordew::notify_resource_updated(\"runlog://surfaces\")",
        "  \"Added.\"",
        "}",
        "",
        "#' Connect a watch",
        "#'",
        "#' Asks the user to connect their watch on a web page.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "connect_watch <- function() {",
        "  mordew::elicit_url(\"https://example.com/connect\", \"Connect your watch.\")",
        "}"
      )
    )
  )
  port <- free_port()
  server <- processx::process$new(
    rscript(),
    c(
      "--no-init-file",
      "-e",
      paste0(
        ".libPaths(",
        paste(
          deparse(
            .libPaths()
          ),
          collapse = ""
        ),
        "); runlog::run_mcp_server(transport = \"http\", workers = 1, port = ",
        port,
        ")"
      )
    )
  )
  withr::defer(
    server$kill()
  )
  post <- function(message) {
    handle <- curl::new_handle(
      postfields = json_line(
        message
      )
    )
    curl::handle_setheaders(
      handle,
      "Content-Type" = "application/json",
      Accept = "application/json, text/event-stream"
    )
    jsonlite::fromJSON(
      rawToChar(
        curl::curl_fetch_memory(
          paste0(
            "http://127.0.0.1:",
            port,
            "/mcp"
          ),
          handle
        )$content
      ),
      simplifyVector = FALSE
    )
  }
  deadline <- Sys.time() + 30
  while (
    inherits(
      try(
        post(
          list(
            jsonrpc = "2.0",
            id = 0,
            method = "ping"
          )
        ),
        silent = TRUE
      ),
      "try-error"
    ) &&
      Sys.time() < deadline
  ) {
    Sys.sleep(
      0.2
    )
  }

  expect_equal(
    post(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "echo",
          arguments = list(
            text = "trail é"
          )
        )
      )
    )$result$content[[1]]$text,
    "trail é"
  )
  expect_equal(
    post(
      list(
        jsonrpc = "2.0",
        id = 2,
        method = "resources/list"
      )
    )$result$resources[[1]]$uri,
    "runlog://surfaces"
  )
  expect_equal(
    post(
      list(
        jsonrpc = "2.0",
        id = 3,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      )
    )$result$contents[[1]]$text,
    "road, trail, track"
  )
  expect_identical(
    curl::curl_fetch_memory(
      paste0(
        "http://127.0.0.1:",
        port,
        "/health"
      )
    )$status_code,
    200L
  )
  handle <- curl::new_handle(
    postfields = '{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"count_laps","_meta":{"progressToken":"p1"}}}'
  )
  curl::handle_setheaders(
    handle,
    "Content-Type" = "application/json",
    Accept = "application/json, text/event-stream"
  )
  stream <- curl::curl_fetch_memory(
    paste0(
      "http://127.0.0.1:",
      port,
      "/mcp"
    ),
    handle
  )
  events <- grep(
    "^data: ",
    strsplit(
      rawToChar(
        stream$content
      ),
      "\n"
    )[[1]],
    value = TRUE
  )
  expect_match(
    curl::parse_headers_list(
      stream$headers
    )[["content-type"]],
    "text/event-stream",
    fixed = TRUE
  )
  expect_identical(
    events,
    c(
      'data: {"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"p1","progress":1,"total":2}}',
      'data: {"jsonrpc":"2.0","id":4,"result":{"content":[{"type":"text","text":"2 laps"}]}}'
    )
  )
  mcp <- paste0(
    "http://127.0.0.1:",
    port,
    "/mcp"
  )
  handle <- curl::new_handle(
    postfields = '{"jsonrpc":"2.0","id":5,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{"elicitation":{"url":{}}},"clientInfo":{"name":"test","version":"1"}}}'
  )
  curl::handle_setheaders(
    handle,
    "Content-Type" = "application/json",
    Accept = "application/json, text/event-stream"
  )
  session <- curl::parse_headers_list(
    curl::curl_fetch_memory(
      mcp,
      handle
    )$headers
  )[["mcp-session-id"]]
  handle <- curl::new_handle(
    postfields = '{"jsonrpc":"2.0","id":6,"method":"tools/call","params":{"name":"count_laps","_meta":{"progressToken":"p2"}}}'
  )
  curl::handle_setheaders(
    handle,
    "Content-Type" = "application/json",
    Accept = "application/json, text/event-stream",
    "Mcp-Session-Id" = session
  )
  received <- ""
  try(
    curl::curl_fetch_stream(
      mcp,
      function(data) {
        received <<- paste0(
          received,
          rawToChar(
            data
          )
        )
        if (grepl("notifications/progress", received, fixed = TRUE)) {
          stop(
            "The connection drops."
          )
        }
      },
      handle
    ),
    silent = TRUE
  )
  ids <- sub(
    "^id: ",
    "",
    grep(
      "^id: ",
      strsplit(
        received,
        "\n"
      )[[1]],
      value = TRUE
    )
  )
  handle <- curl::new_handle()
  curl::handle_setheaders(
    handle,
    Accept = "text/event-stream",
    "Mcp-Session-Id" = session,
    "Last-Event-ID" = ids[[2]]
  )
  resumed <- strsplit(
    rawToChar(
      curl::curl_fetch_memory(
        mcp,
        handle
      )$content
    ),
    "\n"
  )[[1]]

  expect_identical(
    sub(
      "^[0-9a-f]{16}",
      "",
      ids
    ),
    c(
      "-0",
      "-1"
    )
  )
  expect_identical(
    resumed,
    c(
      paste0(
        "id: ",
        sub(
          "1$",
          "2",
          ids[[2]]
        )
      ),
      'data: {"jsonrpc":"2.0","id":6,"result":{"content":[{"type":"text","text":"2 laps"}]}}',
      ""
    )
  )
  post_in_session <- function(body) {
    handle <- curl::new_handle(
      postfields = body
    )
    curl::handle_setheaders(
      handle,
      "Content-Type" = "application/json",
      Accept = "application/json, text/event-stream",
      "Mcp-Session-Id" = session
    )
    curl::curl_fetch_memory(
      mcp,
      handle
    )
  }
  listened <- ""
  listening <- curl::new_handle(
    url = mcp
  )
  curl::handle_setheaders(
    listening,
    Accept = "text/event-stream",
    "Mcp-Session-Id" = session
  )
  pool <- curl::new_pool()
  curl::multi_add(
    listening,
    data = function(data, final) {
      listened <<- paste0(
        listened,
        rawToChar(
          data
        )
      )
    },
    pool = pool
  )
  listen_until <- function(text) {
    deadline <- Sys.time() + 10
    while (!grepl(text, listened, fixed = TRUE) && Sys.time() < deadline) {
      curl::multi_run(
        timeout = 0.2,
        pool = pool
      )
    }
  }
  post_in_session(
    '{"jsonrpc":"2.0","id":7,"method":"resources/subscribe","params":{"uri":"runlog://surfaces"}}'
  )
  listen_until(
    "data: "
  )
  post_in_session(
    '{"jsonrpc":"2.0","id":8,"method":"tools/call","params":{"name":"add_surface"}}'
  )
  listen_until(
    "resources/updated"
  )
  required <- jsonlite::fromJSON(
    rawToChar(
      post_in_session(
        '{"jsonrpc":"2.0","id":9,"method":"tools/call","params":{"name":"connect_watch"}}'
      )$content
    ),
    simplifyVector = FALSE
  )
  page <- required$error$data$elicitations[[1]]$elicitationId
  handle <- curl::new_handle(
    postfields = paste0(
      '{"elicitationId":"',
      page,
      '"}'
    )
  )
  curl::handle_setheaders(
    handle,
    "Content-Type" = "application/json"
  )
  completed <- curl::curl_fetch_memory(
    paste0(
      "http://127.0.0.1:",
      port,
      "/elicitation/complete"
    ),
    handle
  )
  listen_until(
    "elicitation/complete"
  )
  task <- jsonlite::fromJSON(
    rawToChar(
      post_in_session(
        '{"jsonrpc":"2.0","id":10,"method":"tools/call","params":{"name":"count_laps","task":{},"_meta":{"progressToken":"p3"}}}'
      )$content
    ),
    simplifyVector = FALSE
  )$result$task$taskId
  listen_until(
    "notifications/tasks/status"
  )
  curl::multi_cancel(
    listening
  )
  data <- grep(
    "^data: ",
    strsplit(
      listened,
      "\n"
    )[[1]],
    value = TRUE
  )

  expect_identical(
    data[1:4],
    c(
      "data: ",
      'data: {"jsonrpc":"2.0","method":"notifications/resources/updated","params":{"uri":"runlog://surfaces"}}',
      paste0(
        'data: {"jsonrpc":"2.0","method":"notifications/elicitation/complete","params":{"elicitationId":"',
        page,
        '"}}'
      ),
      paste0(
        'data: {"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"p3","progress":1,"total":2,"_meta":{"io.modelcontextprotocol/related-task":{"taskId":"',
        task,
        '"}}}}'
      )
    )
  )
  expect_match(
    data[[5]],
    paste0(
      '"method":"notifications/tasks/status","params":{"taskId":"',
      task,
      '","status":"completed"'
    ),
    fixed = TRUE
  )
  expect_identical(
    c(
      required$error$code,
      completed$status_code
    ),
    c(
      -32042L,
      200L
    )
  )
})

test_that("run_mcp_server() refuses a setting that is not a number, or is too small", {
  expect_error(
    run_mcp_server(
      "runlog",
      workers = 0
    ),
    "`workers` must be a whole number, 1 or more.",
    fixed = TRUE
  )
  expect_error(
    run_mcp_server(
      "runlog",
      queue = "a"
    ),
    "`queue` must be a whole number, 0 or more.",
    fixed = TRUE
  )
})

test_that("run_mcp_server() names the setting it cannot take, before it starts the workers", {
  started <- FALSE
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      started <<- TRUE
    }
  )
  wrong <- list(
    list(
      list(
        port = "abc"
      ),
      "`port` must be a whole number from 1 to 65535."
    ),
    list(
      list(
        port = NULL
      ),
      "`port` must be a whole number from 1 to 65535."
    ),
    list(
      list(
        host = NULL
      ),
      "`host` must be a string."
    ),
    list(
      list(
        workers = Inf
      ),
      "`workers` must be a whole number, 1 or more."
    ),
    list(
      list(
        workers = 1.5
      ),
      "`workers` must be a whole number, 1 or more."
    ),
    list(
      list(
        tool_calls = -1
      ),
      "`tool_calls` must be a number, 0 or more."
    )
  )

  for (case in wrong) {
    expect_error(
      do.call(
        run_mcp_server,
        c(
          list(
            "runlog",
            transport = "http"
          ),
          case[[1]]
        )
      ),
      case[[2]],
      fixed = TRUE
    )
  }
  expect_false(
    started
  )
})

test_that("run_mcp_server() refuses a timeout the workers cannot take", {
  for (timeout in list("a", 0, 3e6)) {
    expect_error(
      run_mcp_server(
        "runlog",
        timeout = timeout
      ),
      "`timeout` must be a number of seconds above 0 and at most 2147483, or `Inf`.",
      fixed = TRUE
    )
  }
})
