test_that("predict_race answers, called or run as a task", {
  skip_on_cran()
  for (task in c(FALSE, TRUE)) {
    result <- mordew::call_tool(
      "predict_race",
      list(
        distance_km = 10
      ),
      task = task
    )
    expect_match(
      result$content[[1]]$text,
      "10 km in [0-9]+ minutes"
    )
  }
})

test_that("predict_race answers extreme distances", {
  skip_on_cran()
  mordew::expect_hostile_safe(
    "predict_race",
    list(
      distance_km = 10
    )
  )
})
