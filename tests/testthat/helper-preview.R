preview_run <- function(
  file,
  steps = character(),
  responses = preview_server(),
  port = "8100"
) {
  skip_on_cran()
  skip_if(
    !nzchar(
      Sys.which(
        "node"
      )
    )
  )
  script <- withr::local_tempfile(
    fileext = ".js"
  )
  writeLines(
    gsub(
      "(?s).*<script>|</script>.*",
      "",
      read_text(
        preview_file(
          file
        )
      ),
      perl = TRUE
    ),
    script
  )
  input <- withr::local_tempfile(
    fileext = ".json"
  )
  jsonlite::write_json(
    list(
      steps = as.list(
        steps
      ),
      responses = responses,
      port = port
    ),
    input,
    auto_unbox = TRUE,
    null = "null"
  )
  jsonlite::fromJSON(
    processx::run(
      "node",
      c(
        test_path(
          "preview_harness.js"
        ),
        script,
        input
      ),
      env = c(
        "current",
        TZ = "Europe/Paris"
      )
    )$stdout,
    simplifyVector = FALSE
  )
}

js_value <- function(
  value
) {
  jsonlite::toJSON(
    value,
    auto_unbox = TRUE,
    null = "null"
  )
}

# a message that the frame of the page posts to the development client
page_says <- function(
  message
) {
  sprintf(
    "hear(frame().contentWindow, 'http://127.0.0.1:8101', %s)",
    js_value(
      c(
        list(
          jsonrpc = "2.0"
        ),
        message
      )
    )
  )
}

calls_tool <- "fire('call', 'submit')"

page_starts <- c(
  calls_tool,
  page_says(
    list(
      method = "ui/notifications/sandbox-proxy-ready",
      params = empty_object()
    )
  ),
  page_says(
    list(
      id = 1,
      method = "ui/initialize",
      params = list(
        protocolVersion = "2026-01-26",
        appInfo = list(
          name = "year_chart",
          version = "1.0.0"
        ),
        appCapabilities = list(
          availableDisplayModes = list(
            "inline"
          )
        )
      )
    )
  )
)

page_is_ready <- c(
  page_starts,
  page_says(
    list(
      method = "ui/notifications/initialized"
    )
  )
)

preview_tools <- list(
  list(
    name = "summarise_runs",
    description = "Totals of a year.",
    inputSchema = list(
      type = "object",
      properties = list(
        year = list(
          type = "integer"
        ),
        surface = list(
          type = "string"
        ),
        by_month = list(
          type = "boolean"
        )
      ),
      required = list(
        "year",
        "surface"
      )
    ),
    "_meta" = list(
      ui = list(
        resourceUri = "ui://runlog/year_chart"
      )
    )
  ),
  list(
    name = "get_runs",
    inputSchema = list(
      type = "object"
    ),
    "_meta" = list(
      ui = list(
        visibility = list(
          "app"
        )
      )
    )
  ),
  list(
    name = "fastest_runs",
    inputSchema = list(
      type = "object"
    ),
    "_meta" = list(
      ui = list(
        visibility = list(
          "model"
        )
      )
    )
  )
)

preview_page <- list(
  uri = "ui://runlog/year_chart",
  mimeType = "text/html;profile=mcp-app",
  text = "<p>Year chart</p>",
  "_meta" = list(
    ui = list(
      csp = list(
        resourceDomains = list(
          "https://cdn.example.com"
        )
      ),
      permissions = list(
        geolocation = empty_object(),
        clipboardWrite = empty_object()
      ),
      prefersBorder = FALSE
    )
  )
)

preview_result <- list(
  content = list(
    list(
      type = "text",
      text = "Totals of 2025"
    )
  ),
  "_meta" = list(
    "mordew/widget" = list(
      html = "<div id=\"chart\"></div>"
    )
  )
)

server_response <- function(
  result
) {
  list(
    list(
      jsonrpc = "2.0",
      id = 2,
      result = result
    )
  )
}

server_error <- function(
  code,
  message
) {
  list(
    list(
      jsonrpc = "2.0",
      id = 2,
      error = list(
        code = code,
        message = message
      )
    )
  )
}

# what the server answers to the development client, by method
preview_server <- function(
  ...
) {
  responses <- list(
    "tools/list" = server_response(
      list(
        tools = preview_tools
      )
    ),
    "resources/read" = server_response(
      list(
        contents = list(
          preview_page
        )
      )
    ),
    "tools/call" = server_response(
      preview_result
    )
  )
  changed <- list(
    ...
  )
  responses[names(changed)] <- changed
  responses
}

posted_to <- function(
  shown,
  to = "frame"
) {
  lapply(
    Filter(
      function(post) {
        post$to == to
      },
      shown$posted
    ),
    function(post) {
      post$message[
        intersect(
          c(
            "id",
            "method",
            "params",
            "result",
            "error"
          ),
          names(
            post$message
          )
        )
      ]
    }
  )
}
