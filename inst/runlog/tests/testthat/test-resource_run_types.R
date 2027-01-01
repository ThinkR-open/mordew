test_that("run_types is read as text", {
  skip_on_cran()
  mordew::expect_resource(
    "runlog://types",
    "interval: "
  )
})
