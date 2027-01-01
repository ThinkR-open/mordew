test_that("add_note keeps the text written by the model of the client", {
  skip_on_cran()
  new_log()
  on.exit(
    new_log()
  )
  mordew::call_tool(
    "add_note",
    list(
      date = "2024-01-02"
    ),
    sample = "Well done!"
  )
  expect_identical(
    notes()$note,
    "Well done!"
  )
})
