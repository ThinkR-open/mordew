test_that("route_starts gives the starts of the routes", {
  skip_on_cran()
  result <- mordew::call_tool(
    "route_starts"
  )
  expect_match(
    result$content[[1]]$text,
    "River loop"
  )
})
