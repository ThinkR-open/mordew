test_that("add_runs writes the runs in the log", {
  skip_on_cran()
  new_log()
  on.exit(
    new_log()
  )
  before <- nrow(
    runs()
  )
  result <- mordew::call_tool(
    "add_runs",
    list(
      runs = list(
        list(
          date = "2025-12-30",
          type = "easy",
          distance_km = 8.5,
          duration_min = 50
        ),
        list(
          date = "2025-12-31",
          type = "race",
          distance_km = 10,
          duration_min = 45
        )
      )
    )
  )
  expect_identical(
    result$content[[1]]$text,
    "2 runs added."
  )
  expect_identical(
    nrow(
      runs()
    ),
    before + 2L
  )
})
