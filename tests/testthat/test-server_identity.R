test_that("server_identity() reads the identity of an installed package", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  cat(
    "Answers questions about a running log.\nUse summarise_runs for yearly volume.",
    file = file.path(
      path,
      "inst",
      "mordew",
      "instructions.md"
    )
  )
  cat(
    "URL: https://runlog.example, https://github.com/runlog/runlog\n",
    file = file.path(
      path,
      "DESCRIPTION"
    ),
    append = TRUE
  )
  local_install(
    path
  )
  withr::defer(
    unloadNamespace(
      "runlog"
    )
  )

  expect_no_warning(
    identity <- server_identity(
      "runlog"
    )
  )
  expect_equal(
    identity,
    list(
      name = "runlog",
      version = read.dcf(
        file.path(
          path,
          "DESCRIPTION"
        ),
        "Version"
      )[[1]],
      title = "What the Server Does (One Line, Title Case)",
      description = "What the server does (one paragraph).",
      websiteUrl = "https://runlog.example",
      instructions = paste0(
        "Answers questions about a running log.\n",
        "Use summarise_runs for yearly volume."
      )
    )
  )
})

test_that("server_identity() refuses a package without instructions", {
  path <- local_dev_package()
  unlink(
    file.path(
      path,
      "inst",
      "mordew",
      "instructions.md"
    )
  )

  expect_error(
    server_identity(
      "runlog"
    ),
    "`runlog` has no inst/mordew/instructions.md."
  )
})

test_that("server_identity() takes the icons of the documentation of the package", {
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' runlog",
        "#'",
        "#' Answers about runs.",
        "#' @mcpIcon https://runlog.example/icon.png mimeType=image/png",
        "\"_PACKAGE\""
      )
    )
  )

  expect_identical(
    server_identity(
      "runlog"
    )$icons,
    list(
      list(
        src = "https://runlog.example/icon.png",
        mimeType = "image/png"
      )
    )
  )
})

test_that("server_identity() reads the instructions as UTF-8", {
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  writeLines(
    "Répond aux questions sur un carnet de course.",
    file.path(
      path,
      "inst",
      "mordew",
      "instructions.md"
    ),
    useBytes = TRUE
  )
  local_install(
    path
  )
  withr::defer(
    unloadNamespace(
      "runlog"
    )
  )

  expect_identical(
    Encoding(
      server_identity(
        "runlog"
      )$instructions
    ),
    "UTF-8"
  )
})
