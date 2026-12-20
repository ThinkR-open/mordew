test_that("install_dev_deps() installs only the missing packages", {
  installed <- NULL
  local_mocked_bindings(
    install.packages = function(
      pkgs,
      ...
    ) {
      installed <<- pkgs
    },
    .package = "utils"
  )

  install_dev_deps(
    c(
      "testthat",
      "notapkgxyz"
    )
  )

  expect_equal(
    installed,
    "notapkgxyz"
  )
})

test_that("install_dev_deps() defaults to the development packages", {
  installed <- NULL
  local_mocked_bindings(
    install.packages = function(
      pkgs,
      ...
    ) {
      installed <<- pkgs
    },
    .package = "utils"
  )
  local_mocked_bindings(
    dev_packages = function() "notapkgxyz"
  )

  install_dev_deps()

  expect_equal(
    installed,
    "notapkgxyz"
  )
})

test_that("suggested_versions() gives the least version mordew asks for each package it suggests", {
  local_mocked_bindings(
    packageDescription = function(
      ...
    ) {
      "\n    dockerfiler (>=\n    1.0.1),\n    ggplot2,\n    testthat (>= 3.0.0)"
    },
    .package = "utils"
  )

  expect_identical(
    suggested_versions()[c(
      "dockerfiler",
      "testthat",
      "ggplot2"
    )],
    c(
      dockerfiler = "1.0.1",
      testthat = "3.0.0",
      ggplot2 = "0"
    )
  )
})

test_that("dev_packages() lists what the dev scripts call, not the test dependencies of mordew", {
  expect_setequal(
    dev_packages(),
    c(
      "desc",
      "devtools",
      "dockerfiler",
      "pkgload",
      "roxygen2",
      "rsconnect",
      "testthat",
      "usethis"
    )
  )
})

test_that("install_dev_deps() installs a package older than the version mordew asks for", {
  installed <- NULL
  local_mocked_bindings(
    install.packages = function(
      pkgs,
      ...
    ) {
      installed <<- pkgs
    },
    .package = "utils"
  )
  local_mocked_bindings(
    suggested_versions = function() {
      c(
        testthat = "999.0.0",
        withr = "0"
      )
    }
  )

  install_dev_deps(
    c(
      "testthat",
      "withr"
    )
  )

  expect_identical(
    installed,
    "testthat"
  )
})

test_that("install_dev_deps() says which packages it installs", {
  local_mocked_bindings(
    install.packages = function(
      pkgs,
      ...
    ) {},
    .package = "utils"
  )

  expect_message(
    install_dev_deps(
      c(
        "testthat",
        "notapkgxyz",
        "notapkgabc"
      )
    ),
    "Installing notapkgxyz, notapkgabc",
    fixed = TRUE
  )
})

test_that("install_dev_deps() says when there is nothing to install", {
  local_mocked_bindings(
    install.packages = function(
      pkgs,
      ...
    ) {
      stop(
        "Nothing to install."
      )
    },
    .package = "utils"
  )

  expect_message(
    install_dev_deps(
      "testthat"
    ),
    "Every development dependency is already installed",
    fixed = TRUE
  )
})
