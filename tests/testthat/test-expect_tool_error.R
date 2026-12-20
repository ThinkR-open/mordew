test_that("expect_tool_error() passes on an error result that matches", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_success(
    expect_tool_error(
      "echo",
      regexp = "Missing argument `text`",
      package = "runlog"
    )
  )
})

test_that("expect_tool_error() fails on a successful result", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_failure(
    expect_tool_error(
      "echo",
      list(
        text = "trail"
      ),
      package = "runlog"
    ),
    "Tool `echo` did not return an error."
  )
})

test_that("expect_tool_error() fails on an error that does not match", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_failure(
    expect_tool_error(
      "fail_always",
      regexp = "Rain",
      package = "runlog"
    ),
    "The error of tool `fail_always` does not match `Rain`:\nNo runs today."
  )
})

test_that("expect_tool_error() fails on a result without content", {
  for (is_error in c(FALSE, TRUE)) {
    local_mocked_bindings(
      call_tool = function(
        ...
      ) {
        list(
          content = list(),
          isError = is_error
        )
      }
    )

    expect_failure(
      expect_tool_error(
        "echo",
        regexp = "Missing argument",
        package = "runlog"
      )
    )
  }
})

test_that("expect_tool_error() fails on a worker that stopped or a timeout, which are not errors of the tool", {
  for (text in c(
    "The worker running the tool stopped: 19",
    "The tool did not finish within 60 seconds."
  )) {
    local_mocked_bindings(
      call_tool = function(
        ...
      ) {
        list(
          content = list(
            list(
              type = "text",
              text = text
            )
          ),
          isError = TRUE
        )
      }
    )

    expect_failure(
      expect_tool_error(
        "echo",
        package = "runlog"
      ),
      paste0(
        "Tool `echo` did not return an error of its own:\n",
        text
      ),
      fixed = TRUE
    )
  }
})

test_that("expect_tool_error() and expect_text() take a regexp that is one string", {
  expect_error(
    expect_tool_error(
      "echo",
      regexp = c(
        "Missing",
        "argument"
      ),
      package = "runlog"
    ),
    "`regexp` must be one string or NULL.",
    fixed = TRUE
  )
  expect_error(
    expect_text(
      "The surfaces.",
      c(
        "The",
        "surfaces"
      ),
      "resource `runlog://surfaces`"
    ),
    "`regexp` must be one string or NULL.",
    fixed = TRUE
  )
})
