test_that("add_app() writes a page that an MCP client reads", {
  skip_if_not_installed(
    "processx"
  )
  path <- local_runlog()
  suppressMessages(
    add_app(
      "year_chart",
      mordew_wd = path
    )
  )
  write_texts(
    path
  )
  suppressMessages(
    roxygen2::roxygenise(
      path,
      load_code = "source"
    )
  )
  local_dev_package(
    path
  )

  expect_identical(
    read_resource(
      "ui://runlog/year_chart",
      package = "runlog"
    )$contents[[1]][c(
      "mimeType",
      "text"
    )],
    list(
      mimeType = "text/html;profile=mcp-app",
      text = read_text(
        file.path(
          path,
          "inst",
          "app",
          "year_chart.html"
        )
      )
    )
  )
})

test_that("add_app() writes a page that talks to the client", {
  path <- local_runlog()
  suppressMessages(
    add_app(
      "year_chart",
      mordew_wd = path
    )
  )
  page <- read_text(
    file.path(
      path,
      "inst",
      "app",
      "year_chart.html"
    )
  )

  for (method in c(
    "ui/initialize",
    "ui/notifications/initialized",
    "ui/notifications/tool-result",
    "ui/notifications/size-changed",
    "ui/resource-teardown",
    "ping"
  )) {
    expect_match(
      page,
      paste0(
        '"',
        method,
        '"'
      ),
      fixed = TRUE
    )
  }
  expect_match(
    page,
    'appInfo: {name: "year_chart", version: "1.0.0"}',
    fixed = TRUE
  )
})

test_that("add_app() writes the test that reads the page through an MCP client", {
  path <- local_runlog()
  suppressMessages(
    add_app(
      "year_chart",
      mordew_wd = path
    )
  )

  expect_match(
    read_text(
      file.path(
        path,
        "tests",
        "testthat",
        "test-app_year_chart.R"
      )
    ),
    'mordew::expect_resource\\(\\s*"ui://runlog/year_chart"'
  )
  expect_match(
    read_text(
      file.path(
        path,
        "tests",
        "testthat",
        "test-app_year_chart.R"
      )
    ),
    "Write draw() in inst/app/year_chart.html, and remove its TODO.",
    fixed = TRUE
  )
})

test_that("add_app() gives the tag to paste on the tool", {
  expect_message(
    add_app(
      "year_chart",
      mordew_wd = local_runlog()
    ),
    "#' @mcpApp ui://runlog/year_chart",
    fixed = TRUE
  )
})

test_that("add_app() keeps a page that is already there, and writes nothing", {
  path <- local_runlog()
  page <- file.path(
    path,
    "inst",
    "app",
    "year_chart.html"
  )
  dir.create(
    dirname(
      page
    ),
    recursive = TRUE
  )
  writeLines(
    "My page",
    page
  )

  expect_error(
    add_app(
      "year_chart",
      mordew_wd = path
    ),
    "year_chart.html already exists.",
    fixed = TRUE
  )
  expect_identical(
    readLines(
      page
    ),
    "My page"
  )
  expect_false(
    file.exists(
      file.path(
        path,
        "R",
        "app_year_chart.R"
      )
    )
  )
})
