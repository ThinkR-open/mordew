test_that("no helper has the name of a function of the package", {
  helpers <- new.env()
  files <- list.files(
    test_path(),
    "^helper",
    full.names = TRUE
  )
  for (file in files) {
    sys.source(
      file,
      helpers
    )
  }

  expect_identical(
    intersect(
      ls(
        helpers
      ),
      ls(
        asNamespace(
          "mordew"
        )
      )
    ),
    character()
  )
})
