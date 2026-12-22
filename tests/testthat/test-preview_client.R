test_that("the development client lists the tools that have a page, with the arguments to write", {
  shown <- preview_run(
    "client.html"
  )

  expect_identical(
    shown$fetched,
    list(
      list(
        url = "/rpc",
        method = "POST",
        headers = list(
          "Content-Type" = "application/json"
        ),
        body = list(
          method = "tools/list"
        )
      )
    )
  )
  expect_identical(
    shown[c(
      "options",
      "description",
      "arguments",
      "note"
    )],
    list(
      options = list(
        "summarise_runs"
      ),
      description = "Totals of a year.",
      arguments = "{\n  \"year\": 0,\n  \"surface\": \"\"\n}",
      note = ""
    )
  )
  expect_match(
    shown$schema,
    "\"by_month\": {\n      \"type\": \"boolean\"",
    fixed = TRUE
  )
})

test_that("the development client says so when no tool has a page, or when the server does not answer", {
  expect_identical(
    preview_run(
      "client.html",
      responses = preview_server(
        "tools/list" = server_response(
          list(
            tools = preview_tools[2]
          )
        )
      )
    )[c(
      "options",
      "note"
    )],
    list(
      options = list(),
      note = "No tool of this server has an @mcpApp."
    )
  )
  expect_identical(
    preview_run(
      "client.html",
      responses = preview_server(
        "tools/list" = NULL
      )
    )$note,
    "The development server did not answer: Failed to fetch"
  )
})

test_that("the development client reads the page and gives it to a sandbox on the other origin", {
  shown <- preview_run(
    "client.html",
    page_starts[1:2]
  )

  expect_identical(
    shown$fetched[[2]]$body,
    list(
      method = "resources/read",
      params = list(
        uri = "ui://runlog/year_chart"
      )
    )
  )
  expect_identical(
    shown$frames,
    list(
      list(
        src = "http://127.0.0.1:8101/?uri=ui%3A%2F%2Frunlog%2Fyear_chart",
        sandbox = "allow-scripts allow-same-origin",
        allow = "geolocation; clipboard-write",
        srcdoc = "",
        className = "",
        height = "",
        shown = TRUE
      )
    )
  )
  expect_identical(
    shown$posted,
    list(
      list(
        to = "frame",
        origin = "http://127.0.0.1:8101",
        message = list(
          method = "ui/notifications/sandbox-resource-ready",
          params = list(
            html = "<p>Year chart</p>",
            csp = preview_page[["_meta"]]$ui$csp,
            permissions = list(
              geolocation = empty_object(),
              clipboardWrite = empty_object()
            )
          ),
          jsonrpc = "2.0"
        )
      )
    )
  )
})

test_that("the development client draws a border around a page that does not refuse it, and reads a page sent as a blob", {
  page <- preview_page
  page[["_meta"]] <- NULL
  page$text <- NULL
  page$blob <- jsonlite::base64_enc(
    charToRaw(
      enc2utf8(
        "<p>Année</p>"
      )
    )
  )

  shown <- preview_run(
    "client.html",
    page_starts[1:2],
    preview_server(
      "resources/read" = server_response(
        list(
          contents = list(
            page
          )
        )
      )
    )
  )

  expect_identical(
    shown$frames[[1]][c(
      "allow",
      "className"
    )],
    list(
      allow = "",
      className = "bordered"
    )
  )
  expect_identical(
    posted_to(
      shown
    )[[1]]$params,
    list(
      html = "<p>Année</p>"
    )
  )
})

test_that("the development client shows no page when the arguments are not JSON, or when the server has no page", {
  unread <- preview_run(
    "client.html",
    c(
      "elements.arguments.value = '{year: 2025'",
      calls_tool
    )
  )

  expect_match(
    unread$note,
    "^The arguments are not JSON: .+"
  )
  expect_identical(
    unread$frames,
    list()
  )
  expect_identical(
    preview_run(
      "client.html",
      calls_tool,
      preview_server(
        "resources/read" = server_error(
          -32002,
          "Resource not found"
        )
      )
    )[c(
      "note",
      "frames"
    )],
    list(
      note = "Resource not found",
      frames = list()
    )
  )
})

test_that("the development client answers ui/initialize, and sends nothing more before the page is initialized", {
  shown <- preview_run(
    "client.html",
    page_starts
  )

  expect_identical(
    posted_to(
      shown
    )[-1],
    list(
      list(
        id = 1L,
        result = list(
          protocolVersion = "2026-01-26",
          hostInfo = list(
            name = "mordew-preview",
            version = "1.0.0"
          ),
          hostCapabilities = list(
            openLinks = empty_object(),
            serverTools = empty_object(),
            serverResources = empty_object(),
            logging = empty_object(),
            sandbox = list(
              permissions = list(
                geolocation = empty_object(),
                clipboardWrite = empty_object()
              ),
              csp = preview_page[["_meta"]]$ui$csp
            )
          ),
          hostContext = list(
            toolInfo = list(
              tool = preview_tools[[1]]
            ),
            theme = "light",
            displayMode = "inline",
            availableDisplayModes = list(
              "inline"
            ),
            containerDimensions = list(
              width = 600L
            ),
            locale = "fr-FR",
            timeZone = "Europe/Paris",
            userAgent = "mordew-preview",
            platform = "web"
          )
        )
      )
    )
  )
  expect_length(
    shown$fetched,
    2
  )
})

test_that("the development client sends the arguments, calls the tool, then sends its result, once the page is initialized", {
  shown <- preview_run(
    "client.html",
    c(
      "elements.arguments.value = '{\"year\": 2025, \"surface\": \"trail\"}'",
      page_is_ready,
      page_says(
        list(
          method = "ui/notifications/initialized"
        )
      )
    )
  )
  arguments <- list(
    year = 2025L,
    surface = "trail"
  )

  expect_identical(
    posted_to(
      shown
    )[-(1:2)],
    list(
      list(
        method = "ui/notifications/tool-input",
        params = list(
          arguments = arguments
        )
      ),
      list(
        method = "ui/notifications/tool-result",
        params = preview_result
      )
    )
  )
  expect_identical(
    lapply(
      shown$fetched,
      `[[`,
      "body"
    )[-(1:2)],
    list(
      list(
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = arguments
        )
      )
    )
  )
})

test_that("the development client tells the page that a tool call the server refuses is cancelled", {
  shown <- preview_run(
    "client.html",
    page_is_ready,
    preview_server(
      "tools/call" = server_error(
        -32602,
        "`year` must be an integer."
      )
    )
  )

  expect_identical(
    posted_to(
      shown
    )[[4]],
    list(
      method = "ui/notifications/tool-cancelled",
      params = list(
        reason = "`year` must be an integer."
      )
    )
  )
})

test_that("the development client relays the calls of the page to the tools it may call, and its reads", {
  shown <- preview_run(
    "client.html",
    c(
      page_is_ready,
      page_says(
        list(
          id = 2,
          method = "tools/call",
          params = list(
            name = "get_runs",
            arguments = list(
              year = 2024
            )
          )
        )
      ),
      page_says(
        list(
          id = 3,
          method = "tools/call",
          params = list(
            name = "fastest_runs"
          )
        )
      ),
      page_says(
        list(
          id = 4,
          method = "resources/read",
          params = list(
            uri = "runlog://surfaces"
          )
        )
      )
    )
  )

  expect_identical(
    posted_to(
      shown
    )[-(1:4)],
    list(
      list(
        id = 2L,
        result = preview_result
      ),
      list(
        id = 3L,
        error = list(
          code = -32602L,
          message = "The page may not call `fastest_runs`: its @mcpVisibility has no app."
        )
      ),
      list(
        id = 4L,
        result = list(
          contents = list(
            preview_page
          )
        )
      )
    )
  )
  expect_identical(
    lapply(
      shown$fetched,
      `[[`,
      "body"
    )[-(1:3)],
    list(
      list(
        method = "tools/call",
        params = list(
          name = "get_runs",
          arguments = list(
            year = 2024L
          )
        )
      ),
      list(
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      )
    )
  )
})

test_that("the development client answers the other requests of a page, and opens the links it asks for", {
  shown <- preview_run(
    "client.html",
    c(
      page_is_ready,
      page_says(
        list(
          id = 2,
          method = "ping"
        )
      ),
      page_says(
        list(
          id = 3,
          method = "ui/message",
          params = list(
            role = "user",
            content = list(
              type = "text",
              text = "Show 2024."
            )
          )
        )
      ),
      page_says(
        list(
          id = 4,
          method = "ui/update-model-context",
          params = list(
            structuredContent = list(
              year = 2024
            )
          )
        )
      ),
      page_says(
        list(
          id = 5,
          method = "ui/request-display-mode",
          params = list(
            mode = "fullscreen"
          )
        )
      ),
      page_says(
        list(
          id = 6,
          method = "ui/open-link",
          params = list(
            url = "https://example.com/runs"
          )
        )
      ),
      page_says(
        list(
          id = 7,
          method = "ui/open-link",
          params = list(
            url = "javascript:alert(1)"
          )
        )
      ),
      page_says(
        list(
          id = 8,
          method = "sampling/createMessage"
        )
      )
    )
  )

  expect_identical(
    posted_to(
      shown
    )[-(1:4)],
    list(
      list(
        id = 2L,
        result = empty_object()
      ),
      list(
        id = 3L,
        result = empty_object()
      ),
      list(
        id = 4L,
        result = empty_object()
      ),
      list(
        id = 5L,
        result = list(
          mode = "inline"
        )
      ),
      list(
        id = 6L,
        result = empty_object()
      ),
      list(
        id = 7L,
        error = list(
          code = -32000L,
          message = "Invalid URL"
        )
      ),
      list(
        id = 8L,
        error = list(
          code = -32601L,
          message = "Method not found"
        )
      )
    )
  )
  expect_identical(
    shown$opened,
    list(
      list(
        "https://example.com/runs",
        "_blank",
        "noopener"
      )
    )
  )
})

test_that("the development client follows the height of the page, and tells an initialized page the theme", {
  shown <- preview_run(
    "client.html",
    c(
      calls_tool,
      "fire('theme', 'change', 'dark')",
      page_is_ready[-1],
      page_says(
        list(
          method = "ui/notifications/size-changed"
        )
      ),
      page_says(
        list(
          method = "ui/notifications/size-changed",
          params = list(
            width = 480,
            height = 320
          )
        )
      ),
      "fire('theme', 'change', 'light')"
    )
  )

  expect_identical(
    shown$frames[[1]]$height,
    "320px"
  )
  expect_identical(
    shown$scheme,
    "light"
  )
  expect_identical(
    posted_to(
      shown
    )[[2]]$result$hostContext$theme,
    "dark"
  )
  expect_identical(
    posted_to(
      shown
    )[-(1:4)],
    list(
      list(
        method = "ui/notifications/host-context-changed",
        params = list(
          theme = "light"
        )
      )
    )
  )
})

test_that("the development client asks the page to tear down before it shows another one", {
  shown <- preview_run(
    "client.html",
    c(
      page_is_ready,
      calls_tool,
      page_says(
        list(
          id = "mordew-teardown",
          result = empty_object()
        )
      )
    )
  )

  expect_identical(
    posted_to(
      shown
    )[[5]],
    list(
      id = "mordew-teardown",
      method = "ui/resource-teardown",
      params = list(
        reason = "The developer called a tool."
      )
    )
  )
  expect_identical(
    lapply(
      shown$frames,
      `[[`,
      "shown"
    ),
    list(
      FALSE,
      TRUE
    )
  )
})

test_that("the development client replaces at once a page that was not initialized", {
  shown <- preview_run(
    "client.html",
    c(
      page_starts[1:2],
      calls_tool
    )
  )

  expect_length(
    posted_to(
      shown
    ),
    1
  )
  expect_identical(
    lapply(
      shown$frames,
      `[[`,
      "shown"
    ),
    list(
      FALSE,
      TRUE
    )
  )
})

test_that("the development client ignores what does not come from its page, or is not JSON-RPC", {
  shown <- preview_run(
    "client.html",
    c(
      "hear({}, 'http://127.0.0.1:8101', {jsonrpc: '2.0', id: 1, method: 'ping'})",
      calls_tool,
      "hear({}, 'http://127.0.0.1:8101', {jsonrpc: '2.0', id: 1, method: 'ping'})",
      "hear(frame().contentWindow, 'http://127.0.0.1:8101', {id: 1, method: 'ping'})",
      "hear(frame().contentWindow, 'http://127.0.0.1:8101', null)"
    )
  )

  expect_identical(
    shown$posted,
    list()
  )
})

test_that("the development client logs each message, and shows it once its line is opened", {
  shown <- preview_run(
    "client.html",
    c(
      page_is_ready,
      page_says(
        list(
          method = "notifications/message",
          params = list(
            level = "info",
            data = "Drawn."
          )
        )
      ),
      "elements.log.children[4].children[0].listeners.toggle()"
    )
  )

  expect_identical(
    shown$log,
    list(
      "client \u2192 server: tools/list",
      "server \u2192 client: tools/list, result",
      "client \u2192 server: resources/read",
      "server \u2192 client: resources/read, result",
      "page \u2192 client: ui/notifications/sandbox-proxy-ready",
      "client \u2192 page: ui/notifications/sandbox-resource-ready",
      "page \u2192 client: ui/initialize",
      "client \u2192 page: ui/initialize, result",
      "page \u2192 client: ui/notifications/initialized",
      "client \u2192 page: ui/notifications/tool-input",
      "client \u2192 server: tools/call",
      "server \u2192 client: tools/call, result",
      "client \u2192 page: ui/notifications/tool-result",
      "page \u2192 client: notifications/message"
    )
  )
  expect_identical(
    shown$details[4:5],
    list(
      "",
      "{\n  \"jsonrpc\": \"2.0\",\n  \"method\": \"ui/notifications/sandbox-proxy-ready\",\n  \"params\": {}\n}"
    )
  )
})

test_that("the sandbox tells the development client it is ready, then loads the page it is given", {
  shown <- preview_run(
    "sandbox.html",
    c(
      "hear(window.parent, 'http://127.0.0.1:8100', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-resource-ready', params: {html: '<p>Year chart</p>', permissions: {camera: {}, clipboardWrite: {}}}})"
    ),
    port = "8101"
  )

  expect_identical(
    shown$posted,
    list(
      list(
        to = "parent",
        origin = "http://127.0.0.1:8100",
        message = list(
          jsonrpc = "2.0",
          method = "ui/notifications/sandbox-proxy-ready",
          params = empty_object()
        )
      )
    )
  )
  expect_identical(
    shown$frames,
    list(
      list(
        src = "",
        sandbox = "allow-scripts allow-same-origin allow-forms",
        allow = "camera; clipboard-write",
        srcdoc = "<p>Year chart</p>",
        className = "",
        height = "",
        shown = TRUE
      )
    )
  )
})

test_that("the sandbox takes the sandbox attribute the development client gives, and passes the messages both ways", {
  shown <- preview_run(
    "sandbox.html",
    c(
      "hear(window.parent, 'http://127.0.0.1:8100', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-resource-ready', params: {html: '<p>Year chart</p>', sandbox: 'allow-scripts'}})",
      "hear(frame().contentWindow, 'http://127.0.0.1:8101', {jsonrpc: '2.0', id: 1, method: 'ui/initialize'})",
      "hear(window.parent, 'http://127.0.0.1:8100', {jsonrpc: '2.0', id: 1, result: {}})"
    ),
    port = "8101"
  )

  expect_identical(
    shown$frames[[1]][c(
      "sandbox",
      "allow"
    )],
    list(
      sandbox = "allow-scripts",
      allow = ""
    )
  )
  expect_identical(
    shown$posted[-1],
    list(
      list(
        to = "parent",
        origin = "http://127.0.0.1:8100",
        message = list(
          jsonrpc = "2.0",
          id = 1L,
          method = "ui/initialize"
        )
      ),
      list(
        to = "frame",
        origin = "*",
        message = list(
          jsonrpc = "2.0",
          id = 1L,
          result = empty_object()
        )
      )
    )
  )
})

test_that("the sandbox keeps its own messages from the page, and listens to the development client only", {
  shown <- preview_run(
    "sandbox.html",
    c(
      "hear(window.parent, 'http://127.0.0.1:9999', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-resource-ready', params: {html: '<p>Other</p>'}})",
      "hear({}, 'http://127.0.0.1:8100', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-resource-ready', params: {html: '<p>Other</p>'}})",
      "hear(window.parent, 'http://127.0.0.1:8100', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-resource-ready', params: {html: '<p>Year chart</p>'}})",
      "hear(frame().contentWindow, 'http://127.0.0.1:8101', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-proxy-ready', params: {}})",
      "hear(window.parent, 'http://127.0.0.1:8100', {jsonrpc: '2.0', method: 'ui/notifications/sandbox-other', params: {}})"
    ),
    port = "8101"
  )

  expect_identical(
    shown$frames[[1]]$srcdoc,
    "<p>Year chart</p>"
  )
  expect_length(
    shown$posted,
    1
  )
})
