#' Add a skill
#'
#' Creates `inst/mordew/skills/<name>/SKILL.md` from a template: the
#' instructions that tell the model how to use the tools of the server,
#' which the server serves as a skill.
#'
#' @param name Name of the skill: 1 to 64 lowercase letters, digits and
#'   single hyphens.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the `SKILL.md`. A message gives the
#'   files created and the next step.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_skill(
#'   "year-review",
#'   mordew_wd = path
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
  mordew_wd = get_mordew_wd()
) {
  package <- package_name(
    mordew_wd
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
    mordew_wd,
    "inst",
    "mordew",
    "skills",
    name,
    "SKILL.md"
  )
  refuse_existing(
    path
  )
  fill_names(
    "skill.md",
    path,
    "mordewskill",
    name,
    package
  )
  say_created(
    path,
    "write the description and the steps, then run devtools::test()."
  )
}
