test_that("year_data gives the page the twelve months", {
  skip_on_cran()
  result <- mordew::expect_structured_output(
    "year_data",
    list(
      year = 2025
    )
  )
  expect_length(
    result$structuredContent$months,
    12
  )
})
