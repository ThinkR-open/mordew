test_that("connect_watch is done once the page has written its file", {
  new_log()
  on.exit(
    new_log()
  )
  write_log(
    data.frame(
      watch = "W1"
    ),
    "watch.csv"
  )
  expect_identical(
    connect_watch(),
    "The watch is connected."
  )
})

test_that("connect_watch sends the user to the page", {
  skip_on_cran()
  new_log()
  on.exit(
    new_log()
  )
  mordew::expect_tool_error(
    "connect_watch",
    regexp = "open a web page"
  )
})
