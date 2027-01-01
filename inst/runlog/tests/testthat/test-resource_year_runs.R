test_that("year_runs is read for each year", {
  skip_on_cran()
  mordew::expect_resource(
    "runlog://years/2024",
    "2024-01-02"
  )
  expect_error(
    mordew::read_resource(
      "runlog://years/1999"
    ),
    "No run in 1999"
  )
})

test_that("the year of year_runs is completed", {
  skip_on_cran()
  expect_identical(
    mordew::complete_argument(
      "runlog://years/{year}",
      "year",
      "202"
    ),
    c(
      "2024",
      "2025"
    )
  )
})
