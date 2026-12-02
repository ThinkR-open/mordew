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
#' @export
add_skill <- function(
  name,
  pkg = "."
) {
  fill_names(
    "skill.md",
    file.path(
      pkg,
      "inst",
      "mordew",
      "skills",
      name,
      "SKILL.md"
    ),
    "mordewskill",
    name,
    package_name(
      pkg
    )
  )
}
