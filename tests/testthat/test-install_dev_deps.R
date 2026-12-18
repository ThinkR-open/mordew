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

test_that("suggested_packages() lists the Suggests without versions", {
  expect_contains(
    suggested_packages(),
    "testthat"
  )
})

test_that("dev_packages() lists the Suggests of mordew and what the dev scripts call", {
  expect_contains(
    dev_packages(),
    c(
      "testthat",
      "desc",
      "devtools",
      "rsconnect",
      "usethis"
    )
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
