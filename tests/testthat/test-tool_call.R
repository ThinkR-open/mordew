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
