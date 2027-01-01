test_that("show_run answers with a text, an image, a resource and a link", {
  skip_on_cran()
  result <- mordew::call_tool(
    "show_run",
    list(
      date = "2024-01-02"
    )
  )
  expect_identical(
    vapply(
      result$content,
      `[[`,
      character(1),
      "type"
    ),
    c(
      "text",
      "image",
      "resource",
      "resource_link"
    )
  )
  expect_match(
    result$content[[1]]$text,
    "10.9 km"
  )
})

test_that("show_run says when there is no run", {
  skip_on_cran()
  mordew::expect_tool_error(
    "show_run",
    list(
      date = "1999-01-01"
    ),
    "No run on 1999-01-01"
  )
})
