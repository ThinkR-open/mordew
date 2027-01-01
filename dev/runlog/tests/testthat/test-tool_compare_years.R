test_that("compare_years returns the change as structured content", {
  skip_on_cran()
  result <- mordew::expect_structured_output(
    "compare_years",
    list(
      from = 2024,
      to = 2025
    )
  )
  expect_identical(
    result$structuredContent$runs,
    nrow(
      get_runs(
        2025
      )
    ) -
      nrow(
        get_runs(
          2024
        )
      )
  )
})
