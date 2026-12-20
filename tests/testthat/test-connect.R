test_that("add_connect() declares mordew as the engine and keeps the file out of the build", {
  path <- local_runlog()

  add_connect(
    path
  )

  expect_identical(
    readLines(
      file.path(
        path,
        "_server.yml"
      )
    ),
    "engine: mordew"
  )
  expect_contains(
    readLines(
      file.path(
        path,
        ".Rbuildignore"
      )
    ),
    "^_server\\.yml$"
  )
})

test_that("add_connect() refuses a folder that is not a package, and keeps an existing file unless asked", {
  empty <- withr::local_tempdir()
  path <- local_runlog()
  settings <- file.path(
    path,
    "_server.yml"
  )
  writeLines(
    c(
      "engine: mordew",
      "port: 1"
    ),
    settings
  )

  expect_error(
    add_connect(
      empty
    ),
    "is not a package: it has no DESCRIPTION.",
    fixed = TRUE
  )
  expect_identical(
    list.files(
      empty,
      all.files = TRUE,
      no.. = TRUE
    ),
    character()
  )
  expect_error(
    add_connect(
      path
    ),
    "_server.yml already exists. Use `overwrite = TRUE` to replace it.",
    fixed = TRUE
  )
  add_connect(
    path,
    overwrite = TRUE
  )
  expect_identical(
    readLines(
      settings
    ),
    "engine: mordew"
  )
})

test_that("launch_server() refuses another engine", {
  settings <- withr::local_tempfile(
    lines = "engine: plumber2"
  )

  expect_error(
    launch_server(
      settings
    ),
    "must start with `engine: mordew`"
  )
})

test_that("launch_server() installs the package next to the settings, serves it, and gives the library paths back", {
  skip_if_not_installed(
    "processx"
  )
  withr::local_libpaths(
    .libPaths()
  )
  local_mordew_lib()
  path <- local_tool_package()
  add_connect(
    path
  )
  local_mocked_bindings(
    start_workers = function(
      workers,
      package
    ) {
      NULL
    },
    package_front = function(
      package,
      ...
    ) {
      package
    },
    serve_http = function(
      host,
      port,
      front,
      token
    ) {
      list(
        host = host,
        port = port,
        package = front,
        token = token,
        installed = !from_source(
          find.package(
            front
          )
        )
      )
    }
  )
  libs <- .libPaths()

  served <- launch_server(
    file.path(
      path,
      "_server.yml"
    ),
    host = "localhost",
    port = 3939
  )

  expect_identical(
    served,
    list(
      host = "localhost",
      port = 3939,
      package = "runlog",
      token = NULL,
      installed = TRUE
    )
  )
  expect_identical(
    .libPaths(),
    libs
  )
  expect_identical(
    launch_server(
      file.path(
        path,
        "_server.yml"
      )
    )[c(
      "host",
      "port"
    )],
    list(
      host = "127.0.0.1",
      port = 8000
    )
  )
})

test_that("launch_server() stops when the package next to the settings does not install", {
  withr::local_libpaths(
    .libPaths()
  )
  path <- file.path(
    tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  writeLines(
    "broken <- function(",
    file.path(
      path,
      "R",
      "broken.R"
    )
  )
  add_connect(
    path
  )

  expect_error(
    launch_server(
      file.path(
        path,
        "_server.yml"
      )
    ),
    "had non-zero exit status"
  )
})
