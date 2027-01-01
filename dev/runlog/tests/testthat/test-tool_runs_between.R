test_that("runs_between keeps the runs of the period, 20 rows at most", {
  skip_on_cran()
  result <- mordew::call_tool(
    "runs_between",
    list(
      from = "2024-01-01",
      to = "2024-12-31"
    )
  )
  text <- result$content[[1]]$text
  expect_match(
    text,
    "2024-01-02"
  )
  expect_lte(
    lengths(
      regmatches(
        text,
        gregexpr(
          "2024-",
          text
        )
      )
    ),
    20
  )
})

test_that("runs_between answers extreme dates", {
  skip_on_cran()
  mordew::expect_hostile_safe(
    "runs_between",
    list(
      from = "2024-01-01"
    )
  )
})
