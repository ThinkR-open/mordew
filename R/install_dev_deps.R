#' Install the development dependencies
#'
#' Installs the missing packages among those mordew suggests, desc, devtools,
#' rsconnect and usethis: the tooling used while developing a mordew package,
#' and what its `dev/` scripts call.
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
  missing_deps <- setdiff(
    dev_deps,
    basename(
      find.package(
        dev_deps,
        quiet = TRUE
      )
    )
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
    suggested_packages(),
    "desc",
    "devtools",
    "rsconnect",
    "usethis"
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
