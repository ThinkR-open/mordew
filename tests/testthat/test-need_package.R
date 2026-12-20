test_that("need_package() names the package to install and what needs it", {
  expect_error(
    need_package(
      "notapkgxyz",
      "run_dev(\"ellmer\")"
    ),
    "run_dev(\"ellmer\") needs the package notapkgxyz: install it with `install.packages(\"notapkgxyz\")`.",
    fixed = TRUE
  )
  expect_no_error(
    need_package(
      "utils",
      "anything"
    )
  )
})
