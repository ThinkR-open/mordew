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
#' `AGENTS.md` tells coding agents where things are, what to run after a
#' change and what to ask before; `CLAUDE.md` imports it for Claude Code.
#' Both are yours to edit.
#'
#' @param path Directory to create.
#' @param package_name Name of the package, when the name of the folder is
#'   not a valid one, or is the name of a package R already has.
#' @param overwrite Whether to delete and replace an existing `path`. It
#'   refuses a folder that holds a `.git`, the working directory and the
#'   folders above it.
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
      " or dots, starting with a letter and not ending with a dot. Give the ",
      "name with `package_name =`: the folder keeps its own."
    )
  }
  if (package_name %in% r_packages) {
    stop(
      "`",
      package_name,
      "` is the name of a package R already has: give another one with ",
      "`package_name =`."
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
  keep_work(
    path
  )
  unlink(
    path,
    recursive = TRUE
  )
  message(
    "Creating the directory ",
    path
  )
  created <- suppressWarnings(
    dir.create(
      path,
      recursive = TRUE
    )
  )
  if (!created) {
    stop(
      path,
      " cannot be created."
    )
  }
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

r_packages <- c(
  "mordew",
  "base",
  "compiler",
  "datasets",
  "graphics",
  "grDevices",
  "grid",
  "methods",
  "parallel",
  "splines",
  "stats",
  "stats4",
  "tcltk",
  "tools",
  "utils"
)

keep_work <- function(
  path
) {
  if (
    dir.exists(
      file.path(
        path,
        ".git"
      )
    )
  ) {
    stop(
      path,
      " holds a `.git` folder: `overwrite = TRUE` would delete its history. ",
      "Delete the folder yourself first."
    )
  }
  if (
    dir.exists(path) &&
      startsWith(
        paste0(
          normalizePath(
            getwd(),
            "/"
          ),
          "/"
        ),
        paste0(
          normalizePath(
            path,
            "/"
          ),
          "/"
        )
      )
  ) {
    stop(
      path,
      " is the working directory, or a folder above it: `overwrite = TRUE` ",
      "would delete it."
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
