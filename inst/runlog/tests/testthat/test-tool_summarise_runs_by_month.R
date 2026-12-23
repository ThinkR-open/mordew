test_that("summarise_runs_by_month works", {
  fail(
    "Write a test for summarise_runs_by_month()."
  )
})

test_that("summarise_runs_by_month is exposed with a stable schema", {
  mordew::expect_tool_schema(
    "summarise_runs_by_month"
  )
})

test_that("summarise_runs_by_month answers through an MCP client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "summarise_runs_by_month",
    list()
  )
  expect_match(
    result$content[[1]]$text,
    "Write the text expected from summarise_runs_by_month().",
    fixed = TRUE
  )
})

test_that("summarise_runs_by_month answers extreme arguments", {
  skip_on_cran()
  # with the arguments of a valid call, such as list(year = 2025)
  mordew::expect_hostile_safe(
    "summarise_runs_by_month",
    list()
  )
})
