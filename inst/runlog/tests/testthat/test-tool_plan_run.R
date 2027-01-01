test_that("plan_run asks the user, then the model of the client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "plan_run",
    answer = list(
      legs = "tired"
    ),
    sample = "Run 5 km, slowly."
  )
  expect_identical(
    result$content[[1]]$text,
    "Run 5 km, slowly."
  )
})

test_that("plan_run stops when the user declines", {
  skip_on_cran()
  result <- mordew::call_tool(
    "plan_run",
    answer = "decline",
    sample = "Run 5 km, slowly."
  )
  expect_identical(
    result$content[[1]]$text,
    "No plan: the user did not answer."
  )
})
