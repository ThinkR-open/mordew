test_that("add_widget() writes a widget and its page, which a tool names with the tags it gives", {
  skip_if_not_installed(
    "htmlwidgets"
  )
  path <- local_runlog()
  tags <- NULL
  withCallingHandlers(
    add_widget(
      "plot_totals",
      mordew_wd = path
    ),
    message = function(message) {
      tags <<- c(
        tags,
        grep(
          "^#' @",
          strsplit(
            conditionMessage(
              message
            ),
            "\n"
          )[[1]],
          value = TRUE
        )
      )
      invokeRestart(
        "muffleMessage"
      )
    }
  )
  expect_identical(
    tags,
    c(
      "#' @mcpApp ui://runlog/plot_totals_page",
      "#' @mcpWidget plot_totals"
    )
  )
  writeLines(
    c(
      "#' Totals",
      "#'",
      "#' The totals of a year.",
      "#'",
      "#' @mcpTool",
      "#' @mcpReturns text",
      tags,
      "totals <- function() {",
      "  \"1200 km\"",
      "}"
    ),
    file.path(
      path,
      "R",
      "tool_totals.R"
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
    asNamespace(
      "runlog"
    )$mordew_registry$totals$widget,
    "plot_totals"
  )
  expect_identical(
    read_resource(
      "ui://runlog/plot_totals_page",
      package = "runlog"
    )$contents[[1]]$text,
    widget_page()
  )
})

test_that("add_widget() writes the tests of the widget and of its page", {
  path <- local_runlog()
  suppressMessages(
    add_widget(
      "plot_totals",
      mordew_wd = path
    )
  )
  test <- function(file) {
    read_text(
      file.path(
        path,
        "tests",
        "testthat",
        file
      )
    )
  }

  expect_match(
    test(
      "test-widget_plot_totals.R"
    ),
    "Write a test for plot_totals().",
    fixed = TRUE
  )
  expect_match(
    test(
      "test-app_plot_totals_page.R"
    ),
    'mordew::expect_resource\\(\\s*"ui://runlog/plot_totals_page"'
  )
})

test_that("add_widget() refuses the name of a page that is already there, and writes nothing", {
  path <- local_runlog()
  suppressMessages(
    add_app(
      "plot_totals_page",
      mordew_wd = path
    )
  )

  expect_error(
    add_widget(
      "plot_totals",
      mordew_wd = path
    ),
    "app_plot_totals_page.R already exists.",
    fixed = TRUE
  )
  expect_false(
    file.exists(
      file.path(
        path,
        "R",
        "widget_plot_totals.R"
      )
    )
  )
})

test_that("add_widget() adds htmlwidgets and htmltools to the Imports of the package, once", {
  path <- local_runlog()
  for (name in c(
    "plot_totals",
    "map_runs"
  )) {
    suppressMessages(
      add_widget(
        name,
        mordew_wd = path
      )
    )
  }
  description <- readLines(
    file.path(
      path,
      "DESCRIPTION"
    )
  )

  expect_identical(
    description[seq(
      grep(
        "^Imports:",
        description
      ),
      length.out = 4
    )],
    c(
      "Imports:",
      "    mordew,",
      "    htmlwidgets,",
      "    htmltools"
    )
  )
  expect_false(
    any(
      grepl(
        " $",
        description
      )
    )
  )
})
