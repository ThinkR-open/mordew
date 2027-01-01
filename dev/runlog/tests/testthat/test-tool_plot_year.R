test_that("plot_year answers with an image", {
  skip_on_cran()
  result <- mordew::call_tool(
    "plot_year",
    list(
      year = 2025,
      cumulative = TRUE
    )
  )
  expect_identical(
    result$content[[1]]$mimeType,
    "image/png"
  )
})
