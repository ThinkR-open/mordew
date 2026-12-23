test_that("add_tool() creates a file defining the tool", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )

  add_tool(
    "summarise_runs",
    mordew_wd = path
  )

  env <- new.env()
  sys.source(
    file.path(
      path,
      "R",
      "tool_summarise_runs.R"
    ),
    envir = env
  )
  expect_true(
    is.function(
      env$summarise_runs
    )
  )
})

test_that("add_tool() creates the test file of the tool", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )

  add_tool(
    "summarise_runs",
    mordew_wd = path
  )

  expect_match(
    readLines(
      file.path(
        path,
        "tests",
        "testthat",
        "test-tool_summarise_runs.R"
      )
    ),
    "summarise_runs",
    all = FALSE
  )
})

test_that("add_tool() snapshots the schema of the tool in its tests", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )

  add_tool(
    "summarise_runs",
    mordew_wd = path
  )

  expect_match(
    paste(
      readLines(
        file.path(
          path,
          "tests",
          "testthat",
          "test-tool_summarise_runs.R"
        )
      ),
      collapse = "\n"
    ),
    'mordew::expect_tool_schema\\(\\s*"summarise_runs"'
  )
})

test_that("add_tool() tests the tool against extreme arguments", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )

  add_tool(
    "summarise_runs",
    mordew_wd = path
  )

  expect_match(
    paste(
      readLines(
        file.path(
          path,
          "tests",
          "testthat",
          "test-tool_summarise_runs.R"
        )
      ),
      collapse = "\n"
    ),
    'mordew::expect_hostile_safe\\(\\s*"summarise_runs"'
  )
})

test_that("add_tool() tests what the tool sends to a client", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )

  add_tool(
    "summarise_runs",
    mordew_wd = path
  )

  expect_match(
    paste(
      readLines(
        file.path(
          path,
          "tests",
          "testthat",
          "test-tool_summarise_runs.R"
        )
      ),
      collapse = "\n"
    ),
    'mordew::call_tool\\(\\s*"summarise_runs"'
  )
})

test_that("add_tool() refuses an existing tool", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )
  add_tool(
    "summarise_runs",
    mordew_wd = path
  )

  expect_error(
    add_tool(
      "summarise_runs",
      mordew_wd = path
    ),
    "already exists"
  )
})

test_that("add_tool() refuses a test file that already exists, and writes nothing", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )
  test <- file.path(
    path,
    "tests",
    "testthat",
    "test-tool_summarise_runs.R"
  )
  writeLines(
    "# a test written before its tool",
    test
  )

  expect_error(
    add_tool(
      "summarise_runs",
      mordew_wd = path
    ),
    "test-tool_summarise_runs.R already exists.",
    fixed = TRUE
  )
  expect_identical(
    readLines(
      test
    ),
    "# a test written before its tool"
  )
  expect_false(
    file.exists(
      file.path(
        path,
        "R",
        "tool_summarise_runs.R"
      )
    )
  )
})

test_that("add_tool() adds a tool the registry roclet registers", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  add_tool(
    "summarise_runs",
    mordew_wd = path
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
  env <- new.env()
  sys.source(
    file.path(
      path,
      "R",
      "mordew_registry.R"
    ),
    envir = env
  )

  expect_named(
    env$mordew_registry,
    "summarise_runs"
  )
})

test_that("add_tool() refuses a name R already uses", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )

  for (name in c(
    "print",
    "list",
    "T",
    "lm",
    "...",
    "..1"
  )) {
    expect_error(
      add_tool(
        name,
        mordew_wd = path
      ),
      paste0(
        "`",
        name,
        "` is a name R already uses: the tool's function would hide it."
      ),
      fixed = TRUE
    )
  }
})

test_that("add_tool() refuses a name that is not syntactic before writing", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )

  expect_error(
    add_tool(
      "my-tool",
      mordew_wd = path
    ),
    "`my-tool` is not a syntactic name",
    fixed = TRUE
  )
  expect_false(
    file.exists(
      file.path(
        path,
        "R",
        "tool_my-tool.R"
      )
    )
  )
})

test_that("add_tool() refuses a folder that is not a package, and writes nothing", {
  path <- tempfile()

  expect_error(
    add_tool(
      "summarise_runs",
      mordew_wd = path
    ),
    "is not a package: it has no DESCRIPTION.",
    fixed = TRUE
  )
  expect_false(
    file.exists(
      path
    )
  )
})

test_that("add_tool() needs a name that is one string", {
  path <- local_runlog()

  for (name in list(
    NULL,
    NA,
    c(
      "a",
      "b"
    )
  )) {
    expect_error(
      add_tool(
        name,
        mordew_wd = path
      ),
      "`name` must be a string.",
      fixed = TRUE
    )
  }
})

test_that("add_tool() finds a function the package already has, however it is written", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  writeLines(
    c(
      "laps = function() 1",
      "`paces` <- function() 2",
      "  splits <- function() 3"
    ),
    file.path(
      path,
      "R",
      "helpers.R"
    )
  )

  for (name in c(
    "laps",
    "paces",
    "splits"
  )) {
    expect_error(
      add_tool(
        name,
        mordew_wd = path
      ),
      paste0(
        "`",
        name,
        "` is already a function of the package, in "
      ),
      fixed = TRUE
    )
  }
  writeLines(
    "broken <- function( {",
    file.path(
      path,
      "R",
      "broken.R"
    )
  )
  expect_no_error(
    add_tool(
      "tempo",
      mordew_wd = path
    )
  )
})

test_that("add_tool() and add_resource() refuse the name of a function the package already has", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  add_tool(
    "surfaces",
    mordew_wd = path
  )

  expect_error(
    add_tool(
      "run_mcp_server",
      mordew_wd = path
    ),
    "`run_mcp_server` is already a function of the package, in ",
    fixed = TRUE
  )
  expect_error(
    add_resource(
      "surfaces",
      mordew_wd = path
    ),
    "`surfaces` is already a function of the package, in ",
    fixed = TRUE
  )
  expect_false(
    file.exists(
      file.path(
        path,
        "R",
        "resource_surfaces.R"
      )
    )
  )
})
