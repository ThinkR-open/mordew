test_that("export_runs writes in the root of the client, and only once", {
  skip_on_cran()
  root <- normalizePath(
    tempfile(),
    "/",
    mustWork = FALSE
  )
  dir.create(
    root
  )
  uri <- paste0(
    "file://",
    if (!startsWith(root, "/")) "/",
    root
  )
  mordew::call_tool(
    "export_runs",
    list(
      year = 2024
    ),
    roots = uri
  )
  expect_identical(
    nrow(
      utils::read.csv(
        file.path(
          root,
          "runlog-2024.csv"
        )
      )
    ),
    nrow(
      get_runs(
        2024
      )
    )
  )
  mordew::expect_tool_error(
    "export_runs",
    list(
      year = 2024
    ),
    "already exists",
    roots = uri
  )
})

test_that("export_runs says when the client has no folder", {
  skip_on_cran()
  mordew::expect_tool_error(
    "export_runs",
    list(
      year = 2024
    ),
    "gives no folder"
  )
  mordew::expect_tool_error(
    "export_runs",
    list(
      year = 2024
    ),
    "gives no folder",
    roots = "https://runlog.example"
  )
})
