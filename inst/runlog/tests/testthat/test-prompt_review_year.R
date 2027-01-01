test_that("review_year gives the model the plot, then the question", {
  skip_on_cran()
  messages <- mordew::get_prompt(
    "review_year",
    list(
      year = "2025"
    )
  )$messages
  expect_identical(
    messages[[1]]$content$type,
    "image"
  )
  expect_match(
    messages[[2]]$content$text,
    "2025"
  )
})
