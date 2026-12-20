test_that("mordewapp is read through an MCP client, its draw() written", {
  skip_on_cran()
  page <- mordew::expect_resource(
    "ui://mordewexample/mordewapp",
    "ui/initialize"
  )
  testthat::expect(
    !grepl(
      "TODO",
      page$contents[[1]]$text,
      fixed = TRUE
    ),
    "Write draw() in inst/app/mordewapp.html, and remove its TODO."
  )
})
