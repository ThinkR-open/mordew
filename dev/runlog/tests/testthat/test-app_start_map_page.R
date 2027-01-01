test_that("start_map_page is read through an MCP client", {
  skip_on_cran()
  mordew::expect_resource(
    "ui://runlog/start_map_page",
    "ui/initialize"
  )
})
