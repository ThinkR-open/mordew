test_that("tool_call() describes a call by its tool and its arguments", {
  expect_identical(
    tool_call(
      "fastest_runs",
      n = 3,
      type = "interval"
    ),
    list(
      tool = "fastest_runs",
      args = list(
        n = 3,
        type = "interval"
      )
    )
  )
})

test_that("tool_call() takes named arguments only", {
  expect_error(
    tool_call(
      "longest_runs",
      5
    ),
    "The arguments of `tool_call()` are named.",
    fixed = TRUE
  )
  expect_error(
    tool_call(
      "longest_runs",
      n = 5,
      "trail"
    ),
    "The arguments of `tool_call()` are named.",
    fixed = TRUE
  )
})

test_that("tool_call() takes a parameter whose name begins as tool does, and tool itself", {
  expect_identical(
    list(
      tool_call(
        "convert",
        to = "pdf",
        t = 1
      ),
      tool_call(
        "pick",
        tool = "hammer"
      ),
      tool_call(
        tool = "convert",
        to = "pdf"
      )
    ),
    list(
      list(
        tool = "convert",
        args = list(
          to = "pdf",
          t = 1
        )
      ),
      list(
        tool = "pick",
        args = list(
          tool = "hammer"
        )
      ),
      list(
        tool = "convert",
        args = list(
          to = "pdf"
        )
      )
    )
  )
  expect_error(
    tool_call(
      to = "pdf"
    ),
    "`tool_call()` takes the name of a tool first.",
    fixed = TRUE
  )
})
