test_that("expect_hostile_safe() passes on a tool that answers extreme values", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_success(
    expect_hostile_safe(
      "echo",
      list(
        text = "trail"
      ),
      package = "runlog"
    )
  )
})

test_that("expect_hostile_safe() refuses an unknown tool", {
  local_dev_package()

  expect_error(
    expect_hostile_safe(
      "nope",
      package = "runlog"
    ),
    "`runlog` has no tool named `nope`."
  )
})

test_that("expect_hostile_safe() fails on a tool that hangs on an extreme value", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Wait",
        "#'",
        "#' Waits for some seconds.",
        "#'",
        "#' @param seconds Seconds to wait.",
        "#'",
        "#' @mcpTool",
        "#' @mcpType seconds type_number(min = 0)",
        "#' @mcpReturns text",
        "nap <- function(seconds) {",
        "  Sys.sleep(min(seconds, 60))",
        "  \"Done.\"",
        "}"
      )
    )
  )

  expect_failure(
    expect_hostile_safe(
      "nap",
      list(
        seconds = 0
      ),
      package = "runlog",
      timeout = 1
    ),
    "Tool `nap` failed with `seconds` = 1.797693e+308:\nThe server did not answer `tools/call` within 1 seconds.",
    fixed = TRUE
  )
})

test_that("expect_hostile_safe() fails on a tool that stops its worker", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Echo the text",
        "#'",
        "#' Sends the text back.",
        "#'",
        "#' @param text Text to send back.",
        "#'",
        "#' @mcpTool",
        "#' @mcpType text type_string()",
        "#' @mcpReturns text",
        "echo <- function(text) {",
        "  if (nchar(text) > 1000) quit(save = \"no\", status = 1)",
        "  text",
        "}"
      )
    )
  )

  expect_failure(
    expect_hostile_safe(
      "echo",
      list(
        text = "trail"
      ),
      package = "runlog"
    ),
    "Tool `echo` failed with `text` = a string of 100000 characters:\nThe worker running the tool stopped",
    fixed = TRUE
  )
})

test_that("expect_hostile_safe() runs the tool for every call, beyond the rate limit of the server", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Note a run",
        "#'",
        "#' Notes six fields of a run.",
        "#'",
        "#' @param a Field of the run.",
        "#' @param b Field of the run.",
        "#' @param c Field of the run.",
        "#' @param d Field of the run.",
        "#' @param e Field of the run.",
        "#' @param f Field of the run.",
        "#'",
        "#' @mcpTool",
        "#' @mcpType a type_string()",
        "#' @mcpType b type_string()",
        "#' @mcpType c type_string()",
        "#' @mcpType d type_string()",
        "#' @mcpType e type_string()",
        "#' @mcpType f type_string()",
        "#' @mcpReturns text",
        "note_run <- function(a, b, c, d, e, f) {",
        "  if (f == \"\") quit(save = \"no\", status = 1)",
        "  \"Noted.\"",
        "}"
      )
    )
  )

  expect_failure(
    expect_hostile_safe(
      "note_run",
      list(
        a = "x",
        b = "x",
        c = "x",
        d = "x",
        e = "x",
        f = "x"
      ),
      package = "runlog"
    ),
    "Tool `note_run` failed with `f` = a string of 0 characters:\nThe worker running the tool stopped",
    fixed = TRUE
  )
})

test_that("unsafe_answer() keeps a tool that stops its worker or runs past the timeout", {
  answer <- function(text) {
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

  expect_identical(
    lapply(
      c(
        "The worker running the tool stopped: 19",
        "The tool did not finish within 60 seconds.",
        "`f` must be a string."
      ),
      function(text) {
        unsafe_answer(
          answer(
            text
          )
        )
      }
    ),
    list(
      "The worker running the tool stopped: 19",
      "The tool did not finish within 60 seconds.",
      NULL
    )
  )
})

test_that("expect_hostile_safe() calls a tool that takes nothing extreme, with its arguments as given", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Stop",
        "#'",
        "#' Stops the worker.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "crash <- function() {",
        "  quit(save = \"no\", status = 1)",
        "}"
      )
    )
  )

  expect_failure(
    expect_hostile_safe(
      "crash",
      package = "runlog"
    ),
    "Tool `crash` failed with its arguments as given:\nThe worker running the tool stopped",
    fixed = TRUE
  )
})

test_that("expect_hostile_safe() fails on arguments the schema rejects", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_failure(
    expect_hostile_safe(
      "echo",
      package = "runlog"
    ),
    "The arguments of `echo` are not valid: Missing argument `text`.",
    fixed = TRUE
  )
})

test_that("unsafe_answer() takes a result without content as safe", {
  expect_null(
    unsafe_answer(
      list(
        content = list(),
        isError = TRUE
      )
    )
  )
})
