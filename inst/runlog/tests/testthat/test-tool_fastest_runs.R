test_that("fastest_runs works", {
  fail(
    "Write a test for fastest_runs()."
  )
})

test_that("fastest_runs is exposed with a stable schema", {
  mordew::expect_tool_schema(
    "fastest_runs"
  )
})

test_that("fastest_runs answers through an MCP client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "fastest_runs",
    list()
  )
  expect_match(
    result$content[[1]]$text,
    "Write the text expected from fastest_runs().",
    fixed = TRUE
  )
})

test_that("fastest_runs answers extreme arguments", {
  skip_on_cran()
  # with the arguments of a valid call, such as list(year = 2025)
  mordew::expect_hostile_safe(
    "fastest_runs",
    list()
  )
})
