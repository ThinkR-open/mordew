test_that("create_mordew() names the package after the path", {
  path <- file.path(
    tempfile(),
    "runlog"
  )

  create_mordew_quietly(
    path
  )

  expect_equal(
    read.dcf(
      file.path(
        path,
        "DESCRIPTION"
      ),
      "Package"
    )[[1]],
    "runlog"
  )
})

test_that("create_mordew() refuses an existing path", {
  path <- tempfile()
  dir.create(
    path
  )

  expect_error(
    create_mordew_quietly(
      path
    ),
    "already exists"
  )
})

test_that("create_mordew() refuses a path that is a file, and keeps the file", {
  path <- tempfile()
  writeLines(
    "precious",
    path
  )

  expect_error(
    create_mordew_quietly(
      path
    ),
    "already exists"
  )
  expect_identical(
    readLines(
      path
    ),
    "precious"
  )
})

test_that("create_mordew(overwrite = TRUE) replaces an existing path", {
  path <- tempfile()
  dir.create(
    path
  )
  file.create(
    file.path(
      path,
      "old.R"
    )
  )

  create_mordew_quietly(
    path,
    overwrite = TRUE
  )

  expect_false(
    file.exists(
      file.path(
        path,
        "old.R"
      )
    )
  )
})

test_that("create_mordew() adds the server instructions", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_true(
    file.exists(
      file.path(
        path,
        "inst",
        "mordew",
        "instructions.md"
      )
    )
  )
})

test_that("create_mordew() adds the dev scripts", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_setequal(
    list.files(
      file.path(
        path,
        "dev"
      )
    ),
    c(
      "01_start.R",
      "02_dev.R",
      "03_deploy.R",
      "evals.R"
    )
  )
})

test_that("create_mordew() adds a script that runs the evals of the package", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_match(
    readLines(
      file.path(
        path,
        "dev",
        "evals.R"
      )
    ),
    "mordew::run_evals(",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("create_mordew() adds a script that prints the results as they are", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_match(
    as.character(
      parse(
        file.path(
          path,
          "dev",
          "evals.R"
        )
      )
    ),
    "print(results)",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("create_mordew() adds a script that keeps the results of failed evals", {
  path <- tempfile()
  results <- data.frame(
    question = "Longest runs?",
    run = 1L,
    passed = FALSE,
    calls = 'longest_runs {"n":3}'
  )

  create_mordew_quietly(
    path
  )
  withr::local_dir(
    path
  )
  local_mocked_bindings(
    run_evals = function(...) results
  )

  expect_error(
    capture.output(
      source(
        "dev/evals.R",
        local = TRUE
      )
    ),
    "Longest runs?",
    fixed = TRUE
  )
  expect_identical(
    read.csv(
      "dev/evals.csv"
    ),
    results
  )
})

test_that("create_mordew() adds a CI workflow that runs the evals", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_match(
    readLines(
      file.path(
        path,
        ".github",
        "workflows",
        "evals.yaml"
      )
    ),
    "Rscript dev/evals.R",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("the evals workflow keeps dev/evals.csv as an artifact, even when the evals fail", {
  path <- tempfile()
  create_mordew_quietly(
    path
  )
  steps <- yaml::read_yaml(
    file.path(
      path,
      ".github",
      "workflows",
      "evals.yaml"
    )
  )$jobs$evals$steps

  expect_identical(
    steps[[length(steps)]][c(
      "if",
      "uses",
      "with"
    )],
    list(
      "if" = "always()",
      uses = "actions/upload-artifact@v7",
      with = list(
        name = "evals",
        path = "dev/evals.csv"
      )
    )
  )
})

test_that("create_mordew() opens the evals in the dev script", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_contains(
    readLines(
      file.path(
        path,
        "dev",
        "02_dev.R"
      )
    ),
    "usethis::edit_file(\"dev/evals.R\")"
  )
})

test_that("create_mordew() checks the package before deploying it", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  calls <- as.list(
    parse(
      file.path(
        path,
        "dev",
        "03_deploy.R"
      )
    )
  )
  expect_identical(
    deparse(
      calls[[1]]
    ),
    "devtools::check()"
  )
  expect_identical(
    Find(
      function(call) {
        identical(
          call[[1]],
          quote(
            mordew::add_dockerfile
          )
        )
      },
      calls
    ),
    quote(
      mordew::add_dockerfile()
    )
  )
})

test_that("create_mordew() keeps dev/ out of the build", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_contains(
    readLines(
      file.path(
        path,
        ".Rbuildignore"
      )
    ),
    "^dev$"
  )
})

test_that("create_mordew() keeps .github/ out of the build", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_contains(
    readLines(
      file.path(
        path,
        ".Rbuildignore"
      )
    ),
    "^\\.github$"
  )
})

test_that("create_mordew() checks the tools in the tests", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_match(
    readLines(
      file.path(
        path,
        "tests",
        "testthat",
        "test-check_tools.R"
      )
    ),
    "mordew::check_tools()",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("create_mordew() sets up testthat", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_true(
    file.exists(
      file.path(
        path,
        "tests",
        "testthat.R"
      )
    )
  )
  expect_equal(
    read.dcf(
      file.path(
        path,
        "DESCRIPTION"
      ),
      "Config/testthat/edition"
    )[[1]],
    "3"
  )
})

test_that("create_mordew() leaves no placeholder behind", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  files <- list.files(
    path,
    recursive = TRUE,
    all.files = TRUE,
    full.names = TRUE
  )
  expect_false(
    any(
      grepl(
        "mordewexample",
        unlist(
          lapply(
            files,
            readLines
          )
        )
      )
    )
  )
})

test_that("create_mordew() adds a NAMESPACE managed by roxygen2", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_equal(
    readLines(
      file.path(
        path,
        "NAMESPACE"
      )
    )[[1]],
    "# Generated by roxygen2: do not edit by hand"
  )
})

test_that("create_mordew() suggests what call_tool() needs", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_contains(
    trimws(
      strsplit(
        read.dcf(
          file.path(
            path,
            "DESCRIPTION"
          ),
          "Suggests"
        )[[1]],
        ","
      )[[1]]
    ),
    c(
      "pkgload",
      "processx"
    )
  )
})

test_that("create_mordew() says what to do about a name or a folder it cannot take", {
  root <- withr::local_tempdir()
  repository <- file.path(
    root,
    "runlog"
  )
  dir.create(
    file.path(
      repository,
      ".git"
    ),
    recursive = TRUE
  )
  file <- file.path(
    root,
    "file"
  )
  writeLines(
    "A file.",
    file
  )

  expect_error(
    create_mordew_quietly(
      file.path(
        root,
        "my-server"
      )
    ),
    "not ending with a dot. Give the name with `package_name =`: the folder keeps its own.",
    fixed = TRUE
  )
  for (name in c(
    "mordew",
    "stats",
    "base"
  )) {
    expect_error(
      create_mordew_quietly(
        file.path(
          root,
          name
        )
      ),
      paste0(
        "`",
        name,
        "` is the name of a package R already has: give another one with `package_name =`."
      ),
      fixed = TRUE
    )
  }
  expect_error(
    create_mordew_quietly(
      file.path(
        file,
        "runlog"
      )
    ),
    "runlog cannot be created.",
    fixed = TRUE
  )
  expect_error(
    create_mordew_quietly(
      repository,
      overwrite = TRUE
    ),
    "runlog holds a `.git` folder: `overwrite = TRUE` would delete its history. Delete the folder yourself first.",
    fixed = TRUE
  )
  inner <- file.path(
    root,
    "outer",
    "inner"
  )
  dir.create(
    inner,
    recursive = TRUE
  )
  withr::local_dir(
    inner
  )
  for (path in c(
    ".",
    ".."
  )) {
    expect_error(
      create_mordew_quietly(
        path,
        package_name = "runlog",
        overwrite = TRUE
      ),
      "is the working directory, or a folder above it: `overwrite = TRUE` would delete it.",
      fixed = TRUE
    )
  }
})

test_that("create_mordew() refuses an invalid package name before writing", {
  path <- file.path(
    tempfile(),
    "my-server"
  )

  expect_error(
    create_mordew_quietly(
      path
    ),
    "`my-server` is not a valid package name",
    fixed = TRUE
  )
  expect_false(
    dir.exists(
      path
    )
  )
})

test_that("create_mordew() says where to install mordew from", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    trimws(
      read.dcf(
        file.path(
          path,
          "DESCRIPTION"
        ),
        "Remotes"
      )[[1]]
    ),
    "ThinkR-open/mordew"
  )
})

test_that("create_mordew() adds a resource in the dev script", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    Find(
      function(call) {
        identical(
          call[[1]],
          quote(
            mordew::add_resource
          )
        )
      },
      as.list(
        parse(
          file.path(
            path,
            "dev",
            "02_dev.R"
          )
        )
      )
    ),
    quote(
      mordew::add_resource(
        name = "name_of_resource"
      )
    )
  )
})

test_that("create_mordew() adds an app in the dev script", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    Find(
      function(call) {
        identical(
          call[[1]],
          quote(
            mordew::add_app
          )
        )
      },
      as.list(
        parse(
          file.path(
            path,
            "dev",
            "02_dev.R"
          )
        )
      )
    ),
    quote(
      mordew::add_app(
        name = "name_of_app"
      )
    )
  )
})

test_that("create_mordew() adds a widget in the dev script", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    Find(
      function(call) {
        identical(
          call[[1]],
          quote(
            mordew::add_widget
          )
        )
      },
      as.list(
        parse(
          file.path(
            path,
            "dev",
            "02_dev.R"
          )
        )
      )
    ),
    quote(
      mordew::add_widget(
        name = "name_of_widget"
      )
    )
  )
})

test_that("create_mordew() adds a prompt in the dev script", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    Find(
      function(call) {
        identical(
          call[[1]],
          quote(
            mordew::add_prompt
          )
        )
      },
      as.list(
        parse(
          file.path(
            path,
            "dev",
            "02_dev.R"
          )
        )
      )
    ),
    quote(
      mordew::add_prompt(
        name = "name_of_prompt"
      )
    )
  )
})

test_that("create_mordew() says what it does", {
  path <- file.path(
    tempfile(),
    "runlog"
  )

  messages <- capture_messages(
    mordew::create_mordew(
      path,
      open = FALSE
    )
  )

  expect_identical(
    messages,
    c(
      paste0(
        "Creating the directory ",
        path,
        "\n"
      ),
      "Copying the skeleton\n",
      "Naming the package runlog\n",
      "Done. Next step: dev/01_start.R\n"
    )
  )
})

test_that("create_mordew() opens the package, unless told not to", {
  opened <- NULL
  local_mocked_bindings(
    open_package = function(path) {
      opened <<- c(
        opened,
        path
      )
    }
  )
  path <- tempfile()

  create_mordew_quietly(
    tempfile(),
    open = FALSE
  )
  suppressMessages(
    mordew::create_mordew(
      path
    )
  )

  expect_identical(
    opened,
    path
  )
})

test_that("open_package() opens an RStudio project when RStudio is available", {
  opened <- NULL
  local_mocked_bindings(
    hasFun = function(name) {
      name == "openProject"
    },
    openProject = function(path) {
      opened <<- path
    },
    .package = "rstudioapi"
  )
  wd <- getwd()

  open_package(
    "runlog"
  )

  expect_identical(
    opened,
    "runlog"
  )
  expect_identical(
    getwd(),
    wd
  )
})

test_that("open_package() moves into the package without RStudio", {
  local_mocked_bindings(
    hasFun = function(name) {
      FALSE
    },
    .package = "rstudioapi"
  )
  withr::local_dir(
    withr::local_tempdir()
  )
  dir.create(
    "runlog"
  )

  open_package(
    "runlog"
  )

  expect_identical(
    basename(
      getwd()
    ),
    "runlog"
  )
})

test_that("create_mordew() keeps the files of RStudio out of the build", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_contains(
    readLines(
      file.path(
        path,
        ".Rbuildignore"
      )
    ),
    c(
      "^.*\\.Rproj$",
      "^\\.Rproj\\.user$"
    )
  )
})

test_that("create_mordew() lists the first steps in dev/01_start.R", {
  path <- tempfile()

  create_mordew_quietly(
    path
  )

  expect_identical(
    vapply(
      parse(
        file.path(
          path,
          "dev",
          "01_start.R"
        )
      ),
      function(call) {
        deparse(
          call[[1]]
        )
      },
      character(1)
    ),
    c(
      "mordew::install_dev_deps",
      "desc::desc_set",
      "desc::desc_set_authors",
      "usethis::use_mit_license",
      "usethis::use_readme_md",
      "usethis::use_git",
      "usethis::use_git_remote",
      "usethis::edit_file"
    )
  )
})

test_that("create_mordew() adds a NEWS.md that R can read", {
  path <- file.path(
    tempfile(),
    "runlog"
  )

  create_mordew_quietly(
    path
  )

  expect_identical(
    readLines(
      file.path(
        path,
        "NEWS.md"
      )
    ),
    c(
      "# runlog 0.0.0.9000",
      "",
      "* First version."
    )
  )
})
