test_that("review_run asks for the review of the run", {
  skip_on_cran()
  mordew::expect_prompt(
    "review_run",
    list(
      year = "2024",
      date = "2024-01-02"
    ),
    "run of 2024-01-02"
  )
})

test_that("the date of review_run is completed within its year", {
  skip_on_cran()
  dates <- mordew::complete_argument(
    "review_run",
    "date",
    "",
    context = list(
      year = "2025"
    )
  )
  expect_true(
    all(
      startsWith(
        dates,
        "2025-"
      )
    )
  )
})
