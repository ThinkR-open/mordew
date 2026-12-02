#' Install the development dependencies
#'
#' Installs the missing packages among those mordew suggests, devtools and
#' rsconnect: the tooling used while developing a mordew package, and what
#' its `dev/` scripts call.
#'
#' @param dev_deps Packages to install when missing.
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
  utils::install.packages(
    setdiff(
      dev_deps,
      basename(
        find.package(
          dev_deps,
          quiet = TRUE
        )
      )
    )
  )
}

dev_packages <- function() {
  c(
    suggested_packages(),
    "devtools",
    "rsconnect"
  )
}

suggested_packages <- function() {
  suggests <- utils::packageDescription(
    "mordew",
    fields = "Suggests"
  )
  trimws(
    sub(
      "\\(.*",
      "",
      strsplit(
        suggests,
        ","
      )[[1]]
    )
  )
}
