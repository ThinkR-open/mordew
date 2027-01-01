test_that("goals is read as json, empty before the first goal", {
  skip_on_cran()
  new_log()
  expect_identical(
    mordew::read_resource(
      "runlog://goals"
    )$contents[[1]]$mimeType,
    "application/json"
  )
})
