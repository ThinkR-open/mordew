#' Create a mordew package
#'
#' Copies the package template into `path`, names the package and opens it.
#'
#' The package comes with `dev/evals.R`, a script that checks, through Claude
#' Code, that the model calls the right tool with the right arguments, and
#' `.github/workflows/evals.yaml`, a workflow that runs it when started by
#' hand. Replace the example cases of the script with questions your users
#' ask, and add an `ANTHROPIC_API_KEY` secret to the repository for the
#' workflow.
#'
#' @param path Directory to create.
#' @param package_name Name of the package.
#' @param overwrite Whether to delete and replace an existing `path`.
#' @param open Whether to open the package: as a project in RStudio, or by
#'   moving the working directory into it elsewhere.
#'
#' @return Nothing: called to write the package.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' list.files(
#'   path
#' )
#' @export
create_mordew <- function(
  path,
  package_name = basename(
    path
  ),
  overwrite = FALSE,
  open = TRUE
) {
  if (
    !grepl(
      "^[A-Za-z][A-Za-z0-9.]*[A-Za-z0-9]$",
      package_name
    )
  ) {
    stop(
      "`",
      package_name,
      "` is not a valid package name: it needs at least two letters, digits",
      " or dots, starting with a letter and not ending with a dot."
    )
  }
  if (
    file.exists(
      path
    ) &&
      !overwrite
  ) {
    stop(
      path,
      " already exists. Use `overwrite = TRUE` to replace it."
    )
  }
  unlink(
    path,
    recursive = TRUE
  )
  message(
    "Creating the directory ",
    path
  )
  dir.create(
    path,
    recursive = TRUE
  )
  message(
    "Copying the skeleton"
  )
  template <- system.file(
    "mordewexample",
    package = "mordew"
  )
  file.copy(
    list.files(
      template,
      full.names = TRUE
    ),
    path,
    recursive = TRUE
  )
  hidden <- list.files(
    path,
    "^REMOVEME"
  )
  file.rename(
    file.path(
      path,
      hidden
    ),
    file.path(
      path,
      sub(
        "REMOVEME",
        "",
        hidden
      )
    )
  )
  message(
    "Naming the package ",
    package_name
  )
  files <- list.files(
    path,
    recursive = TRUE,
    full.names = TRUE
  )
  for (file in files) {
    fill_template(
      file,
      file,
      "mordewexample",
      package_name
    )
  }
  message(
    "Done. Next step: dev/01_start.R"
  )
  if (open) {
    open_package(
      path
    )
  }
}

open_package <- function(
  path
) {
  if (
    requireNamespace(
      "rstudioapi",
      quietly = TRUE
    ) &&
      rstudioapi::hasFun(
        "openProject"
      )
  ) {
    rstudioapi::openProject(
      path
    )
  } else {
    setwd(
      path
    )
  }
}
