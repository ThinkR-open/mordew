test_that("add_dockerfile() writes a Dockerfile that serves the package over HTTP", {
  skip_if_not_installed(
    "dockerfiler"
  )
  path <- local_runlog()

  add_dockerfile(
    path,
    sysreqs = FALSE
  )

  expect_contains(
    readLines(
      file.path(
        path,
        "Dockerfile"
      )
    ),
    c(
      "RUN useradd --create-home mordew",
      "USER mordew",
      "EXPOSE 8080",
      "HEALTHCHECK CMD Rscript -e 'readLines(\"http://127.0.0.1:8080/health\", warn = FALSE)'",
      "CMD [\"Rscript\", \"-e\", \"mordew::run_mcp_server('runlog', transport = 'http', host = '0.0.0.0', port = 8080)\"]"
    )
  )
})

test_that("add_dockerfile() refuses a folder that is not a package, and keeps an existing file unless asked", {
  skip_if_not_installed(
    "dockerfiler"
  )
  path <- local_runlog()
  dockerfile <- file.path(
    path,
    "Dockerfile"
  )
  writeLines(
    "FROM scratch",
    dockerfile
  )

  expect_error(
    add_dockerfile(
      withr::local_tempdir()
    ),
    "is not a package: it has no DESCRIPTION.",
    fixed = TRUE
  )
  expect_error(
    add_dockerfile(
      path,
      sysreqs = FALSE
    ),
    "Dockerfile already exists. Use `overwrite = TRUE` to replace it.",
    fixed = TRUE
  )
  add_dockerfile(
    path,
    overwrite = TRUE,
    sysreqs = FALSE
  )
  expect_contains(
    readLines(
      dockerfile
    ),
    "USER mordew"
  )
})

test_that("install_from_github() installs mordew from GitHub where the Dockerfile asks CRAN for a version", {
  expect_identical(
    install_from_github(
      c(
        "RUN Rscript -e 'remotes::install_version(\"mordew\",upgrade=\"never\", version = \"0.0.0.9084\")'",
        "RUN Rscript -e 'remotes::install_version(\"jsonlite\",upgrade=\"never\", version = \"2.0.0\")'",
        "RUN Rscript -e 'remotes::install_github(\"thinkr-open/mordew@abc\")'"
      )
    ),
    c(
      "RUN Rscript -e 'remotes::install_github(\"ThinkR-open/mordew\")'",
      "RUN Rscript -e 'remotes::install_version(\"jsonlite\",upgrade=\"never\", version = \"2.0.0\")'",
      "RUN Rscript -e 'remotes::install_github(\"thinkr-open/mordew@abc\")'"
    )
  )
})

test_that("add_dockerfile() keeps the Dockerfile out of the build", {
  skip_if_not_installed(
    "dockerfiler"
  )
  path <- local_runlog()

  add_dockerfile(
    path,
    sysreqs = FALSE
  )

  expect_contains(
    readLines(
      file.path(
        path,
        ".Rbuildignore"
      )
    ),
    "^Dockerfile$"
  )
})

test_that("add_dockerfile() keeps the files that hold secrets out of the image", {
  skip_if_not_installed(
    "dockerfiler"
  )
  path <- local_runlog()

  add_dockerfile(
    path,
    sysreqs = FALSE
  )

  expect_contains(
    readLines(
      file.path(
        path,
        ".dockerignore"
      )
    ),
    c(
      ".Renviron",
      ".env"
    )
  )
})

test_that("add_dockerfile() refuses a dockerfiler older than 1.0.1", {
  local_mocked_bindings(
    packageVersion = function(
      pkg
    ) {
      package_version(
        "1.0.0"
      )
    },
    .package = "utils"
  )

  expect_error(
    add_dockerfile(
      tempfile()
    ),
    "add_dockerfile() needs dockerfiler 1.0.1 or later",
    fixed = TRUE
  )
  expect_error(
    add_dockerfile(
      tempfile()
    ),
    'install.packages("dockerfiler")',
    fixed = TRUE
  )
})
