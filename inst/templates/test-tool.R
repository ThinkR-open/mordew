test_that("mordewtool works", {
  fail(
    "Write a test for mordewtool()."
  )
})

test_that("mordewtool is exposed with a stable schema", {
  mordew::expect_tool_schema(
    "mordewtool"
  )
})

test_that("mordewtool answers through an MCP client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "mordewtool",
    list()
  )
  expect_match(
    result$content[[1]]$text,
    "Write the text expected from mordewtool().",
    fixed = TRUE
  )
})

test_that("mordewtool answers extreme arguments", {
  skip_on_cran()
  # with the arguments of a valid call, such as list(year = 2025)
  mordew::expect_hostile_safe(
    "mordewtool",
    list()
  )
})
