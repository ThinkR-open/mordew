#' Add a prompt
#'
#' Creates the prompt file, the text of the prompt in
#' `inst/mordew/prompts/<name>.md`, which the prompt reads, and its test
#' file, from templates. It stops, and writes nothing, when one of these
#' files already exists.
#'
#' @param name Name of the prompt: a syntactic name that R does not already
#'   use, unlike `print` or `lm`.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return Nothing: called to write the three files. A message gives the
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
  text <- file.path(
    mordew_wd,
    "inst",
    "mordew",
    "prompts",
    paste0(
      name,
      ".md"
    )
  )
  refuse_existing(
    text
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
    text,
    "mordewprompt",
    name,
    package
  )
  fill_names(
    "test-prompt.R",
    test_file(
      name,
      mordew_wd,
      "prompt"
    ),
    "mordewprompt",
    name,
    package
  )
  say_created(
    c(
      prompt,
      text,
      test_file(
        name,
        mordew_wd,
        "prompt"
      )
    ),
    write_then_check(
      "the title, the description, the text and the test"
    )
  )
}
