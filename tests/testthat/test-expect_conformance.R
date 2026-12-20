skip_without_suite <- function() {
  skip_on_cran()
  skip_if_not_installed(
    "processx"
  )
  skip_if(
    !nzchar(
      Sys.which(
        "npx"
      )
    ) ||
      on_windows(),
    "The conformance suite needs npx, on macOS or Linux."
  )
}

test_that("expect_conformance() passes when the server passes the scenarios", {
  skip_without_suite()
  local_dev_package()

  expect_success(
    expect_conformance(
      scenarios = "ping",
      package = "runlog"
    )
  )
})

test_that("expect_conformance() fails with the checks the server fails", {
  skip_without_suite()
  local_dev_package()

  expect_failure(
    expect_conformance(
      scenarios = "tools-call-simple-text",
      package = "runlog"
    ),
    "The server fails 1 conformance check:\ntools-call-simple-text: Failed: Unknown tool: test_simple_text",
    fixed = TRUE
  )
})

test_that("expect_conformance() counts the checks the server fails", {
  skip_without_suite()
  local_dev_package()

  expect_failure(
    expect_conformance(
      scenarios = c(
        "tools-call-simple-text",
        "tools-call-image"
      ),
      package = "runlog"
    ),
    "The server fails 2 conformance checks:\n",
    fixed = TRUE
  )
})

test_that("expect_conformance() stops when the suite runs no check", {
  skip_on_cran()
  skip_if_not_installed(
    "processx"
  )
  skip_on_os(
    "windows"
  )
  local_fake_command(
    "npx",
    "exit 1"
  )
  local_dev_package()

  expect_error(
    expect_conformance(
      scenarios = "ping",
      package = "runlog"
    ),
    "The conformance suite ran no check",
    fixed = TRUE
  )
})

test_that("expect_conformance() stops on the scenarios that ran no check, and names them", {
  skip_on_cran()
  skip_if_not_installed(
    "processx"
  )
  skip_on_os(
    "windows"
  )
  local_fake_command(
    "npx",
    c(
      "while [ $# -gt 0 ]; do",
      "  case \"$1\" in --scenario) scenario=$2;; -o) out=$2;; esac",
      "  shift",
      "done",
      "[ \"$scenario\" = ping ] || exit 1",
      "mkdir -p \"$out/ping\"",
      "echo '[{\"id\":\"ping\",\"status\":\"SUCCESS\"}]' > \"$out/ping/checks.json\""
    )
  )
  local_dev_package()

  expect_error(
    expect_conformance(
      scenarios = c(
        "ping",
        "this-scenario-crashes",
        "nonexistent"
      ),
      package = "runlog"
    ),
    "The conformance suite ran no check for these scenarios, which `npx` failed to run or the suite does not know: `this-scenario-crashes`, `nonexistent`.",
    fixed = TRUE
  )
})

test_that("expect_conformance() needs npx before it starts the server", {
  skip_on_os(
    "windows"
  )
  withr::local_envvar(
    PATH = withr::local_tempdir()
  )

  expect_error(
    expect_conformance(
      package = "runlog"
    ),
    "expect_conformance() needs `npx`, from Node.js.",
    fixed = TRUE
  )
})

test_that("expect_conformance() stops when the server does not start, and on Windows", {
  skip_without_suite()
  local_mordew_lib()
  script <- withr::local_tempfile(
    fileext = ".R"
  )
  writeLines(
    "NULL",
    script
  )

  expect_error(
    expect_conformance(
      package = script
    ),
    paste0(
      "The server of `",
      script,
      "` did not start."
    ),
    fixed = TRUE
  )
  local_mocked_bindings(
    on_windows = function() {
      TRUE
    },
    .package = "mordew"
  )
  expect_error(
    expect_conformance(),
    "The conformance suite is not supported on Windows yet.",
    fixed = TRUE
  )
})
