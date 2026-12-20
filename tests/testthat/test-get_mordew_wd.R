test_that("get_mordew_wd() gives the folder of the mordew.wd option, or the working directory", {
  withr::local_options(
    mordew.wd = NULL
  )
  expect_identical(
    get_mordew_wd(),
    "."
  )

  withr::local_options(
    mordew.wd = "runlog"
  )
  expect_identical(
    get_mordew_wd(),
    "runlog"
  )
})

test_that("add_tool() writes in the folder of get_mordew_wd() by default", {
  path <- file.path(
    withr::local_tempdir(),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  withr::local_options(
    mordew.wd = path
  )

  add_tool(
    "longest_runs"
  )

  expect_true(
    file.exists(
      file.path(
        path,
        "R",
        "tool_longest_runs.R"
      )
    )
  )
})
