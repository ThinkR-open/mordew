test_that("year_chart is read through an MCP client, and calls year_data", {
  skip_on_cran()
  mordew::expect_resource(
    "ui://runlog/year_chart",
    "callTool\\(\"year_data\""
  )
})
