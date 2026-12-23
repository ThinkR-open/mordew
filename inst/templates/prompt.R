#' Title of the prompt
#'
#' What the prompt asks the model, so that users know when to pick it.
#'
#' @mcpPrompt
#' @export
mordewprompt <- function() {
  # For an argument: add it to the function with a @param, and no @mcpType
  # since it comes as a string, then put it in the text.
  readLines(
    system.file(
      "mordew",
      "prompts",
      "mordewprompt.md",
      package = "mordewexample"
    )
  )
}
