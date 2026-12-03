test_that("expect_tool_schema() snapshots the definition sent to clients", {
  local_dev_package()

  expect_tool_schema(
    "echo",
    package = "runlog"
  )
})

test_that("expect_tool_schema() refuses an unknown tool", {
  local_dev_package()

  expect_error(
    expect_tool_schema(
      "nope",
      package = "runlog"
    ),
    "`runlog` has no tool named `nope`."
  )
})

test_that("expect_tool_schema() fails once the definition is no longer the one of its snapshot", {
  skip_on_cran()
  withr::local_envvar(
    CI = "false"
  )
  snapper <- local_snapshotter(
    withr::local_tempdir()
  )
  with_description <- function(
    description,
    expect
  ) {
    local_mocked_bindings(
      tool_definition = function(
        tool,
        package
      ) {
        list(
          name = tool,
          description = description
        )
      }
    )
    snapper$start_file(
      "expect_tool_schema",
      "test"
    )
    expect(
      expect_tool_schema(
        "echo",
        package = "runlog"
      )
    )
    snapper$end_file()
  }

  with_description(
    "Sends the text back.",
    function(code) {
      expect_warning(
        code,
        "Adding new snapshot"
      )
    }
  )
  with_description(
    "Sends the text back.",
    expect_success
  )
  with_description(
    "Sends the text back, twice.",
    expect_failure
  )
})
