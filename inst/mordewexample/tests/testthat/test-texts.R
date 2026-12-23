test_that("the texts sent to the model are written", {
  for (file in list.files(
    system.file(
      "mordew",
      package = "mordewexample"
    ),
    "[.]md$",
    recursive = TRUE,
    full.names = TRUE
  )) {
    testthat::expect(
      !any(
        grepl(
          "TODO:",
          readLines(
            file
          ),
          fixed = TRUE
        )
      ),
      paste(
        "Write",
        file,
        "and remove its TODO."
      )
    )
  }
})
