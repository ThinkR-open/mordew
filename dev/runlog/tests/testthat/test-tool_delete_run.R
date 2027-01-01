test_that("delete_run deletes only when the user accepts", {
  skip_on_cran()
  new_log()
  on.exit(
    new_log()
  )
  mordew::expect_tool_error(
    "delete_run",
    list(
      date = "2024-01-02"
    ),
    answer = "decline"
  )
  expect_true(
    "2024-01-02" %in% runs()$date
  )
  result <- mordew::call_tool(
    "delete_run",
    list(
      date = "2024-01-02"
    ),
    answer = list(
      reason = "Entered twice"
    )
  )
  expect_match(
    result$content[[1]]$text,
    "deleted: Entered twice"
  )
  expect_false(
    "2024-01-02" %in% runs()$date
  )
})
