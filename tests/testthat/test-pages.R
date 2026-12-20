page_run <- function(
  page,
  messages,
  expose = ""
) {
  skip_on_cran()
  skip_if(
    !nzchar(
      Sys.which(
        "node"
      )
    )
  )
  html <- paste(
    readLines(
      page
    ),
    collapse = "\n"
  )
  script <- withr::local_tempfile(
    fileext = ".js"
  )
  writeLines(
    sub(
      "function draw(",
      paste0(
        expose,
        "function draw("
      ),
      gsub(
        "(?s).*<script>|</script>.*",
        "",
        html,
        perl = TRUE
      ),
      fixed = TRUE
    ),
    script
  )
  inbox <- withr::local_tempfile(
    fileext = ".json"
  )
  jsonlite::write_json(
    messages,
    inbox,
    auto_unbox = TRUE,
    null = "null"
  )
  harness <- withr::local_tempfile(
    fileext = ".js"
  )
  writeLines(
    c(
      "const fs = require('fs');",
      "const posted = [], listeners = [], elements = {};",
      "function element() { return {textContent: '', innerHTML: '', style: {setProperty(name, value) { this[name] = value; }}, appendChild() {}}; }",
      "const root = element();",
      "root.getBoundingClientRect = () => ({width: 100, height: 50});",
      "global.window = {parent: {postMessage: (message) => posted.push(JSON.parse(JSON.stringify(message)))}, addEventListener: (type, listener) => listeners.push(listener)};",
      "global.document = {documentElement: root, head: element(), createElement: element, getElementById: (id) => elements[id] || (elements[id] = element())};",
      "global.ResizeObserver = function() { this.observe = () => {}; };",
      "console.error = () => {};",
      "eval(fs.readFileSync(process.argv[2], 'utf8'));",
      "(async () => {",
      "  for (const data of JSON.parse(fs.readFileSync(process.argv[3], 'utf8'))) {",
      "    if (data.run) { eval(data.run); } else { listeners.forEach((listener) => listener({source: window.parent, data: data})); }",
      "    await new Promise((resolve) => setTimeout(resolve, 0));",
      "  }",
      "  const shown = {};",
      "  for (const id in elements) shown[id] = elements[id].textContent || elements[id].innerHTML;",
      "  console.log(JSON.stringify({posted: posted, shown: shown, style: root.style}));",
      "})();"
    ),
    harness
  )
  jsonlite::fromJSON(
    processx::run(
      "node",
      c(
        harness,
        script,
        inbox
      )
    )$stdout,
    simplifyVector = FALSE
  )
}

host_message <- function(
  method,
  params = empty_object()
) {
  list(
    jsonrpc = "2.0",
    method = method,
    params = params
  )
}

widget_page_file <- function() {
  system.file(
    "apps",
    "widget.html",
    package = "mordew"
  )
}

app_template <- function() {
  system.file(
    "templates",
    "app.html",
    package = "mordew"
  )
}

initialized_by <- function(
  id
) {
  list(
    jsonrpc = "2.0",
    id = id,
    result = list(
      protocolVersion = "2026-01-26",
      hostContext = list(
        theme = "dark",
        styles = list(
          variables = list(
            "--color-text-primary" = "#eee"
          )
        )
      )
    )
  )
}

failed_tool <- host_message(
  "ui/notifications/tool-result",
  list(
    content = list(
      list(
        type = "text",
        text = "No run in 1999."
      )
    ),
    isError = TRUE
  )
)

test_that("the widget page shows the running tool, an error, a result without widget and a cancel, in the theme of the client", {
  shown <- function(
    message
  ) {
    page_run(
      widget_page_file(),
      list(
        initialized_by(
          "mordew-initialize"
        ),
        message
      )
    )
  }

  expect_identical(
    lapply(
      list(
        host_message(
          "ui/notifications/tool-input",
          list(
            arguments = list(
              year = 1999
            )
          )
        ),
        failed_tool,
        host_message(
          "ui/notifications/tool-result",
          list(
            content = list(
              list(
                type = "text",
                text = "12 runs."
              )
            )
          )
        ),
        host_message(
          "ui/notifications/tool-cancelled",
          list(
            reason = "The user stopped it."
          )
        )
      ),
      function(message) {
        shown(
          message
        )$shown[["mordew-widget"]]
      }
    ),
    list(
      "The tool is running.",
      "No run in 1999.",
      "12 runs.",
      "The tool was cancelled: The user stopped it."
    )
  )
  style <- shown(
    host_message(
      "ui/notifications/host-context-changed",
      list(
        theme = "light"
      )
    )
  )$style
  expect_identical(
    style[c(
      "colorScheme",
      "--color-text-primary"
    )],
    list(
      colorScheme = "light",
      "--color-text-primary" = "#eee"
    )
  )
})

test_that("the app template calls a tool of the server, and shows an error, a cancel and the running tool", {
  called <- page_run(
    app_template(),
    list(
      initialized_by(
        1
      ),
      list(
        run = "callTool('get_runs', {year: 2025}).then(draw);"
      ),
      list(
        jsonrpc = "2.0",
        id = 2,
        result = list(
          structuredContent = list(
            runs = 12
          )
        )
      )
    ),
    expose = "global.callTool = callTool; global.draw = draw; "
  )

  expect_identical(
    called$posted[[3]],
    list(
      id = 2L,
      method = "tools/call",
      params = list(
        name = "get_runs",
        arguments = list(
          year = 2025L
        )
      ),
      jsonrpc = "2.0"
    )
  )
  expect_match(
    called$shown$result,
    "\"runs\": 12",
    fixed = TRUE
  )
  expect_identical(
    lapply(
      list(
        host_message(
          "ui/notifications/tool-input",
          list(
            arguments = empty_object()
          )
        ),
        failed_tool,
        host_message(
          "ui/notifications/tool-cancelled",
          list(
            reason = "Timeout."
          )
        )
      ),
      function(message) {
        page_run(
          app_template(),
          list(
            initialized_by(
              1
            ),
            message
          )
        )$shown$result
      }
    ),
    list(
      "The tool is running.",
      "No run in 1999.",
      "The tool was cancelled: Timeout."
    )
  )
})
