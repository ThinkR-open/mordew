#' Add a skill
#'
#' Creates `inst/mordew/skills/<name>/SKILL.md` from a template: the
#' instructions that tell the model how to use the tools of the server,
#' which the server serves as a skill.
#'
#' @param name Name of the skill: 1 to 64 lowercase letters, digits and
#'   single hyphens.
#' @param pkg Path to the package.
#'
#' @return Nothing: called to write the `SKILL.md`.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path
#' )
#' add_skill(
#'   "year-review",
#'   pkg = path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "inst",
#'     "mordew",
#'     "skills",
#'     "year-review"
#'   )
#' )
#' @export
add_skill <- function(
  name,
  pkg = "."
) {
  package <- package_name(
    pkg
  )
  if (
    !is_skill_name(
      name
    )
  ) {
    stop(
      "`",
      name,
      "` is not the name of a skill: 1 to 64 lowercase letters, digits and ",
      "single hyphens."
    )
  }
  path <- file.path(
    pkg,
    "inst",
    "mordew",
    "skills",
    name,
    "SKILL.md"
  )
  if (
    file.exists(
      path
    )
  ) {
    stop(
      path,
      " already exists."
    )
  }
  fill_names(
    "skill.md",
    path,
    "mordewskill",
    name,
    package
  )
}
