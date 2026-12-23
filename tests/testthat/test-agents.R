test_that("create_mordew() writes an AGENTS.md that names the package, and a CLAUDE.md that imports it", {
  path <- local_runlog()

  agents <- readLines(
    file.path(
      path,
      "AGENTS.md"
    )
  )

  expect_identical(
    agents[[1]],
    "# runlog"
  )
  expect_no_match(
    agents,
    "mordewexample",
    fixed = TRUE
  )
  expect_identical(
    readLines(
      file.path(
        path,
        "CLAUDE.md"
      )
    ),
    "@AGENTS.md"
  )
})

test_that("AGENTS.md only names functions of {mordew} and files of the package that exist", {
  path <- local_runlog()
  agents <- read_text(
    file.path(
      path,
      "AGENTS.md"
    )
  )

  functions <- regmatches(
    agents,
    gregexpr(
      "(?<=mordew::)[a-z_]+(?=\\()",
      agents,
      perl = TRUE
    )
  )[[1]]
  files <- regmatches(
    agents,
    gregexpr(
      "(?<=`)(dev|inst|R|tests)/[A-Za-z0-9_/.-]+(?=`)",
      agents,
      perl = TRUE
    )
  )[[1]]

  expect_gt(
    length(
      functions
    ),
    0
  )
  expect_identical(
    setdiff(
      functions,
      getNamespaceExports(
        "mordew"
      )
    ),
    character()
  )
  expect_gt(
    length(
      files
    ),
    0
  )
  expect_identical(
    files[
      !file.exists(
        file.path(
          path,
          files
        )
      )
    ],
    c(
      "inst/app/",
      "inst/extdata/",
      "R/mordew_registry.R"
    )
  )
})

test_that("create_mordew() keeps the files for agents out of the build", {
  path <- local_runlog()

  expect_contains(
    readLines(
      file.path(
        path,
        ".Rbuildignore"
      )
    ),
    c(
      "^AGENTS\\.md$",
      "^CLAUDE\\.md$"
    )
  )
})

test_that("dev/02_dev.R calls the whole development loop", {
  path <- local_runlog()

  calls <- vapply(
    as.list(
      parse(
        file.path(
          path,
          "dev",
          "02_dev.R"
        )
      )
    ),
    function(call) {
      deparse(
        call[[1]]
      )
    },
    ""
  )

  expect_contains(
    calls,
    c(
      "devtools::document",
      "devtools::test",
      "mordew::run_dev",
      "mordew::preview_apps"
    )
  )
})

test_that("each call of dev/02_dev.R comes with a comment", {
  path <- local_runlog()
  lines <- readLines(
    file.path(
      path,
      "dev",
      "02_dev.R"
    )
  )

  calls <- grep(
    "^[a-z]+::",
    lines
  )

  expect_gt(
    length(
      calls
    ),
    0
  )
  expect_match(
    lines[calls - 1],
    "^# "
  )
})

test_that("each add_*() gives the files it created and the next step", {
  path <- local_runlog()
  expect_created <- function(call, files, next_step) {
    before <- list.files(
      path,
      recursive = TRUE
    )
    message <- paste(
      testthat::capture_messages(
        call
      ),
      collapse = ""
    )
    expect_setequal(
      setdiff(
        list.files(
          path,
          recursive = TRUE
        ),
        before
      ),
      files
    )
    for (file in files) {
      expect_match(
        message,
        file.path(
          path,
          file
        ),
        fixed = TRUE
      )
    }
    expect_match(
      message,
      paste0(
        "Next: ",
        next_step
      ),
      fixed = TRUE
    )
  }
  checked <- ", then run devtools::document() and devtools::test()."

  expect_created(
    mordew::add_tool(
      "totals",
      path
    ),
    c(
      "R/tool_totals.R",
      "tests/testthat/test-tool_totals.R"
    ),
    paste0(
      "write the title, the description, the arguments, the body and the tests",
      checked
    )
  )
  expect_created(
    mordew::add_resource(
      "surfaces",
      path
    ),
    c(
      "R/resource_surfaces.R",
      "tests/testthat/test-resource_surfaces.R"
    ),
    paste0(
      "write the title, the description, the content and the test",
      checked
    )
  )
  expect_created(
    mordew::add_prompt(
      "review_run",
      path
    ),
    c(
      "R/prompt_review_run.R",
      "inst/mordew/prompts/review_run.md",
      "tests/testthat/test-prompt_review_run.R"
    ),
    paste0(
      "write the title, the description, the text and the test",
      checked
    )
  )
  expect_created(
    mordew::add_app(
      "year_chart",
      path
    ),
    c(
      "R/app_year_chart.R",
      "inst/app/year_chart.html",
      "tests/testthat/test-app_year_chart.R"
    ),
    paste0(
      "write the title, the description and draw()",
      checked
    )
  )
  expect_created(
    mordew::add_widget(
      "plot_totals",
      path
    ),
    c(
      "R/widget_plot_totals.R",
      "R/app_plot_totals_page.R",
      "tests/testthat/test-widget_plot_totals.R",
      "tests/testthat/test-app_plot_totals_page.R"
    ),
    paste0(
      "write the function, its test, and the title and description of the page",
      checked
    )
  )
  expect_created(
    mordew::add_skill(
      "year-review",
      path
    ),
    "inst/mordew/skills/year-review/SKILL.md",
    "write the description and the steps, then run devtools::test()."
  )
  expect_created(
    mordew::add_connect(
      path
    ),
    "_server.yml",
    "deploy with rsconnect::deployAPI("
  )
  expect_created(
    mordew::add_mcp_client_config(
      path
    ),
    "runlog.json",
    "install the package, then start Claude Code with the command that mordew::mcp_client_config() gives."
  )
  skip_if_not_installed(
    "dockerfiler",
    "1.0.1"
  )
  expect_created(
    mordew::add_dockerfile(
      path,
      sysreqs = FALSE
    ),
    "Dockerfile",
    paste0(
      "build the image with `docker build -t runlog ",
      path,
      "`"
    )
  )
})

test_that("the test of the page of a widget does not ask for a file that does not exist", {
  path <- local_runlog()
  suppressMessages(
    add_widget(
      "plot_totals",
      path
    )
  )

  expect_no_match(
    readLines(
      file.path(
        path,
        "tests",
        "testthat",
        "test-app_plot_totals_page.R"
      )
    ),
    "inst/app",
    fixed = TRUE
  )
})

test_that("the package has a test that fails until the texts sent to the model are written", {
  path <- local_runlog()
  suppressMessages(
    {
      add_prompt(
        "review_run",
        path
      )
      add_skill(
        "year-review",
        path
      )
    }
  )
  texts <- file.path(
    path,
    "inst",
    "mordew"
  )
  run <- function() {
    as.data.frame(
      testthat::test_file(
        file.path(
          path,
          "tests",
          "testthat",
          "test-texts.R"
        ),
        reporter = "silent",
        env = list2env(
          list(
            system.file = function(...) texts
          ),
          parent = globalenv()
        )
      )
    )
  }

  expect_identical(
    run()$failed,
    3L
  )
  for (file in list.files(
    texts,
    recursive = TRUE,
    full.names = TRUE
  )) {
    writeLines(
      "Written.",
      file
    )
  }
  expect_identical(
    run()$failed,
    0L
  )
})

test_that("the files of add_tool() and add_prompt() say where the arguments go", {
  path <- local_runlog()
  add_tool(
    "totals",
    path
  )
  add_prompt(
    "review_run",
    path
  )
  comments <- function(...) {
    grep(
      "^\\s*#[^']",
      readLines(
        file.path(
          path,
          ...
        )
      ),
      value = TRUE
    )
  }

  expect_match(
    comments(
      "R",
      "tool_totals.R"
    ),
    "required = FALSE",
    fixed = TRUE,
    all = FALSE
  )
  expect_match(
    comments(
      "R",
      "prompt_review_run.R"
    ),
    "@param",
    fixed = TRUE,
    all = FALSE
  )
  for (test in c("test-tool_totals.R", "test-prompt_review_run.R")) {
    expect_match(
      comments(
        "tests",
        "testthat",
        test
      ),
      "arguments",
      fixed = TRUE,
      all = FALSE
    )
  }
})
