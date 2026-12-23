test_that("summarise_runs works", {
  fail(
    "Write a test for summarise_runs()."
  )
})

test_that("summarise_runs is exposed with a stable schema", {
  mordew::expect_tool_schema(
    "summarise_runs"
  )
})

test_that("summarise_runs answers through an MCP client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "summarise_runs",
    list()
  )
  expect_match(
    result$content[[1]]$text,
    "Write the text expected from summarise_runs().",
    fixed = TRUE
  )
})

test_that("summarise_runs answers extreme arguments", {
  skip_on_cran()
  # with the arguments of a valid call, such as list(year = 2025)
  mordew::expect_hostile_safe(
    "summarise_runs",
    list()
  )
})
