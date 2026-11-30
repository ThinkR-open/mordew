test_that("read_resource() reads a resource of the package over stdio", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_identical(
    read_resource(
      "runlog://surfaces",
      package = "runlog"
    ),
    list(
      contents = list(
        list(
          uri = "runlog://surfaces",
          mimeType = "text/plain",
          text = "road, trail, track"
        )
      )
    )
  )
})

test_that("read_resource() fails on a protocol error", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_error(
    read_resource(
      "runlog://shoes",
      package = "runlog"
    ),
    "Resource not found: runlog://shoes",
    fixed = TRUE
  )
})

test_that("read_resource() answers the requests of ask() with the roots it is given", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Roots",
        "#'",
        "#' The first root of the client.",
        "#'",
        "#' @mcpResource runlog://roots",
        "client_roots <- function() {",
        "  mordew::ask(roots = mordew::input_roots())$roots$roots[[1]]$uri",
        "}"
      )
    )
  )

  expect_identical(
    read_resource(
      "runlog://roots",
      package = "runlog",
      roots = "file:///runs"
    )$contents[[1]]$text,
    "file:///runs"
  )
})
