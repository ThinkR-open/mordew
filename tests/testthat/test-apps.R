app_registry <- list(
  summarise_runs = list(
    fun = "summarise_runs",
    tool = list(
      name = "summarise_runs",
      description = "Totals of a year."
    ),
    returns = "text"
  ),
  year_totals = list(
    fun = "year_totals",
    tool = list(
      name = "year_totals",
      description = "Totals of a year, for the page.",
      `_meta` = list(
        ui = list(
          visibility = list(
            "app"
          )
        )
      )
    ),
    returns = "text"
  )
)

apps_capabilities <- list(
  extensions = list(
    "io.modelcontextprotocol/ui" = list(
      mimeTypes = list(
        "text/html;profile=mcp-app"
      )
    )
  )
)

listed_tools <- function(
  text,
  peer = new_peer()
) {
  vapply(
    front_respond(
      text,
      new_front(
        runlog_server,
        app_registry
      ),
      peer
    )$result$tools,
    `[[`,
    "",
    "name"
  )
}

test_that("a client that does not show MCP Apps does not get the tools for the page only", {
  expect_identical(
    listed_tools(
      '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
    ),
    "summarise_runs"
  )
  expect_identical(
    listed_tools(
      modern_request(
        "tools/list"
      )
    ),
    "summarise_runs"
  )
})

test_that("a client that shows MCP Apps gets every tool", {
  expect_identical(
    listed_tools(
      '{"jsonrpc":"2.0","id":1,"method":"tools/list"}',
      new_peer(
        client = apps_capabilities
      )
    ),
    c(
      "summarise_runs",
      "year_totals"
    )
  )
  expect_identical(
    listed_tools(
      modern_request(
        "tools/list",
        meta = paste0(
          '"io.modelcontextprotocol/protocolVersion":"2026-07-28",',
          '"io.modelcontextprotocol/clientCapabilities":',
          '{"extensions":{"io.modelcontextprotocol/ui":{"mimeTypes":["text/html;profile=mcp-app"]}}}'
        )
      )
    ),
    c(
      "summarise_runs",
      "year_totals"
    )
  )
})

test_that("ui_declared() needs the MIME type of MCP Apps in the ui extension", {
  expect_true(
    ui_declared(
      apps_capabilities
    )
  )
  expect_false(
    ui_declared(
      NULL
    )
  )
  expect_false(
    ui_declared(
      list(
        extensions = "ui"
      )
    )
  )
  expect_false(
    ui_declared(
      list(
        extensions = list(
          "io.modelcontextprotocol/ui" = "text/html;profile=mcp-app"
        )
      )
    )
  )
  expect_false(
    ui_declared(
      list(
        extensions = list(
          "io.modelcontextprotocol/ui" = list(
            mimeTypes = list(
              "text/html"
            )
          )
        )
      )
    )
  )
})

test_that("a list of tools that depends on the client is kept by that client only", {
  expect_identical(
    front_respond(
      modern_request(
        "tools/list"
      ),
      new_front(
        runlog_server,
        app_registry
      )
    )$result$cacheScope,
    "private"
  )
})
