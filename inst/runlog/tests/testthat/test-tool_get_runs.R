test_that("get_runs works", {
  fail(
    "Write a test for get_runs()."
  )
})

test_that("get_runs is exposed with a stable schema", {
  mordew::expect_tool_schema(
    "get_runs"
  )
})

test_that("get_runs answers through an MCP client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "get_runs",
    list()
  )
  expect_match(
    result$content[[1]]$text,
    "Write the text expected from get_runs().",
    fixed = TRUE
  )
})

test_that("get_runs answers extreme arguments", {
  skip_on_cran()
  # with the arguments of a valid call, such as list(year = 2025)
  mordew::expect_hostile_safe(
    "get_runs",
    list()
  )
})
