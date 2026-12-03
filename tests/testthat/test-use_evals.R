test_that("use_evals() writes a script that runs the evals of the package", {
  path <- tempfile()
  create_mordew(
    path
  )

  use_evals(
    mordew_wd = path
  )

  expect_match(
    readLines(
      file.path(
        path,
        "dev",
        "evals.R"
      )
    ),
    "mordew::run_evals(",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("use_evals() refuses an existing script", {
  path <- tempfile()
  create_mordew(
    path
  )
  use_evals(
    mordew_wd = path
  )

  expect_error(
    use_evals(
      mordew_wd = path
    ),
    "already exists"
  )
})

test_that("use_evals() writes a CI workflow that runs the script", {
  path <- tempfile()
  create_mordew(
    path
  )

  use_evals(
    mordew_wd = path
  )

  expect_match(
    readLines(
      file.path(
        path,
        ".github",
        "workflows",
        "evals.yaml"
      )
    ),
    "Rscript dev/evals.R",
    fixed = TRUE,
    all = FALSE
  )
})

test_that("use_evals() creates the dev folder when the package has none", {
  path <- tempfile()
  create_mordew(
    path
  )
  unlink(
    file.path(
      path,
      "dev"
    ),
    recursive = TRUE
  )

  expect_identical(
    use_evals(
      mordew_wd = path
    ),
    c(
      TRUE,
      TRUE
    )
  )
})

test_that("use_evals() refuses an existing workflow, and writes nothing", {
  path <- tempfile()
  create_mordew(
    path
  )
  workflow <- file.path(
    path,
    ".github",
    "workflows",
    "evals.yaml"
  )
  dir.create(
    dirname(
      workflow
    ),
    recursive = TRUE
  )
  writeLines(
    "name: mine",
    workflow
  )

  expect_error(
    use_evals(
      mordew_wd = path
    ),
    "evals.yaml already exists.",
    fixed = TRUE
  )
  expect_false(
    file.exists(
      file.path(
        path,
        "dev",
        "evals.R"
      )
    )
  )
})
