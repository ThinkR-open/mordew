#' Simple prompt
#'
#' A simple prompt without arguments.
#'
#' @mcpPrompt
test_simple_prompt <- function() {
  "This is a simple prompt for testing."
}

#' Prompt with arguments
#'
#' A prompt with required arguments.
#'
#' @param arg1 First test argument.
#' @param arg2 Second test argument.
#' @mcpPrompt
#' @mcpComplete arg1 complete_arg
test_prompt_with_arguments <- function(
  arg1,
  arg2
) {
  paste0(
    "Prompt with arguments: arg1='",
    arg1,
    "', arg2='",
    arg2,
    "'"
  )
}

complete_arg <- function(
  value,
  context
) {
  values <- c(
    "paris",
    "park",
    "party"
  )
  values[startsWith(values, value)]
}
