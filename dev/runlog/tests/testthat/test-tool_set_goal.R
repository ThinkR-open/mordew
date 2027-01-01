test_that("set_goal writes the goal, once however often it is called", {
  skip_on_cran()
  new_log()
  on.exit(
    new_log()
  )
  for (i in 1:2) {
    mordew::call_tool(
      "set_goal",
      list(
        year = 2025,
        distance_km = 1800
      )
    )
  }
  expect_length(
    goals(),
    1
  )
  mordew::expect_resource(
    "runlog://goals",
    "1800"
  )
})
