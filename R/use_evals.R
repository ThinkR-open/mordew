#' Set up the evals
#'
#' Creates `dev/evals.R`, a script that checks, through Claude Code, that the
#' model calls the right tool with the right arguments, and
#' `.github/workflows/evals.yaml`, a workflow that runs it when started by
#' hand. Replace the example cases of the script with questions your users
#' ask, and add an `ANTHROPIC_API_KEY` secret to the repository for the
#' workflow.
#'
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Whether each of the two files was copied, as `file.copy()`
#'   gives it.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' use_evals(
#'   path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "dev"
#'   )
#' )
#' @export
use_evals <- function(
  mordew_wd = get_mordew_wd()
) {
  files <- c(
    file.path(
      mordew_wd,
      "dev",
      "evals.R"
    ),
    file.path(
      mordew_wd,
      ".github",
      "workflows",
      "evals.yaml"
    )
  )
  for (file in files) {
    if (
      file.exists(
        file
      )
    ) {
      stop(
        file,
        " already exists."
      )
    }
  }
  for (file in files) {
    dir.create(
      dirname(
        file
      ),
      recursive = TRUE,
      showWarnings = FALSE
    )
  }
  file.copy(
    system.file(
      "templates",
      c(
        "evals.R",
        "evals.yaml"
      ),
      package = "mordew"
    ),
    files
  )
}
