#' Install the development dependencies
#'
#' Installs what the `dev/` scripts of a mordew package call: desc,
#' devtools, dockerfiler, pkgload, roxygen2, rsconnect, testthat and usethis,
#' when one is missing or older than the version mordew asks for.
#'
#' @param dev_deps Packages to install when missing, or older than the
#'   version mordew asks for.
#'
#' @return Nothing: called to install the packages.
#' @examples
#' \dontrun{
#' install_dev_deps()
#' }
#' @export
install_dev_deps <- function(
  dev_deps = dev_packages()
) {
  missing_deps <- Filter(
    needs_install,
    dev_deps
  )
  if (length(missing_deps) == 0) {
    message(
      "Every development dependency is already installed"
    )
    return(
      invisible()
    )
  }
  message(
    "Installing ",
    paste(
      missing_deps,
      collapse = ", "
    )
  )
  utils::install.packages(
    missing_deps
  )
}

dev_packages <- function() {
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
}

needs_install <- function(
  package
) {
  installed <- suppressWarnings(
    utils::packageDescription(
      package,
      fields = "Version"
    )
  )
  least <- suggested_versions()[package]
  is.na(installed) ||
    (!is.na(least) && package_version(installed) < least)
}

suggested_versions <- function() {
  suggests <- trimws(
    gsub(
      "\\s+",
      " ",
      strsplit(
        utils::packageDescription(
          "mordew",
          fields = "Suggests"
        ),
        ","
      )[[1]]
    )
  )
  versions <- sub(
    "^[^(]*(\\(>= *([^)]+)\\))?$",
    "\\2",
    suggests
  )
  versions[!nzchar(versions)] <- "0"
  stats::setNames(
    versions,
    sub(
      " .*",
      "",
      suggests
    )
  )
}
