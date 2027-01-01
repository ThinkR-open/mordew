test_that("months_plot is read as an image", {
  skip_on_cran()
  content <- mordew::read_resource(
    "runlog://plot"
  )$contents[[1]]
  expect_identical(
    content$mimeType,
    "image/png"
  )
})
