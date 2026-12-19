test_that("mordewapp is read through an MCP client", {
  skip_on_cran()
  mordew::expect_resource(
    "ui://mordewexample/mordewapp",
    "ui/initialize"
  )
})
