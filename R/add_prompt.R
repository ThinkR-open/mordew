#' Add a prompt
#'
#' Creates the prompt file, the text of the prompt in
#' `inst/mordew/prompts/<name>.md`, which the prompt reads, and its test
#' file, from templates.
#'
#' @param name Name of the prompt.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the two files.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_prompt(
#'   "review_run",
#'   mordew_wd = path
#' )
#' list.files(
#'   file.path(
#'     path,
#'     "R"
#'   )
#' )
#' @export
add_prompt <- function(
  name,
  mordew_wd = get_mordew_wd()
) {
  prompt <- function_file(
    name,
    mordew_wd,
    "prompt"
  )
  package <- package_name(
    mordew_wd
  )
  fill_names(
    "prompt.R",
    prompt,
    "mordewprompt",
    name,
    package
  )
  fill_names(
    "prompt.md",
    file.path(
      mordew_wd,
      "inst",
      "mordew",
      "prompts",
      paste0(
        name,
        ".md"
      )
    ),
    "mordewprompt",
    name,
    package
  )
  fill_names(
    "test-prompt.R",
    file.path(
      mordew_wd,
      "tests",
      "testthat",
      paste0(
        "test-prompt_",
        name,
        ".R"
      )
    ),
    "mordewprompt",
    name,
    package
  )
}
