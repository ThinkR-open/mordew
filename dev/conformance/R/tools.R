#' Simple text
#'
#' Tests simple text content response.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_simple_text <- function() {
  "This is a simple text response for testing."
}

#' Image content
#'
#' Tests image content response.
#'
#' @mcpTool
#' @mcpReturns content
#' @export
test_image_content <- function() {
  list(
    mordew::content_image(
      asset(
        "pixel.png"
      )
    )
  )
}

#' Audio content
#'
#' Tests audio content response.
#'
#' @mcpTool
#' @mcpReturns content
#' @export
test_audio_content <- function() {
  list(
    mordew::content_audio(
      asset(
        "tone.wav"
      )
    )
  )
}

#' Embedded resource
#'
#' Tests embedded resource content response.
#'
#' @mcpTool
#' @mcpReturns content
#' @export
test_embedded_resource <- function() {
  list(
    mordew::content_resource(
      "test://embedded-resource",
      text = "This is an embedded resource content.",
      mime_type = "text/plain"
    )
  )
}

#' Multiple content types
#'
#' Tests response with multiple content types (text, image, resource).
#'
#' @mcpTool
#' @mcpReturns content
#' @export
test_multiple_content_types <- function() {
  list(
    mordew::content_text(
      "Multiple content types test:"
    ),
    mordew::content_image(
      asset(
        "pixel.png"
      )
    ),
    mordew::content_resource(
      "test://mixed-content-resource",
      text = '{"test":"data","value":123}',
      mime_type = "application/json"
    )
  )
}

#' Logging
#'
#' Tests tool that emits log messages during execution.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_tool_with_logging <- function() {
  for (step in c(
    "Tool execution started",
    "Tool processing data",
    "Tool execution completed"
  )) {
    mordew::log_message(
      step,
      "info"
    )
    Sys.sleep(
      0.05
    )
  }
  "Tool with logging executed successfully"
}

#' Progress
#'
#' Tests tool that reports progress notifications.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_tool_with_progress <- function() {
  for (progress in c(
    0,
    50,
    100
  )) {
    mordew::report_progress(
      progress,
      100
    )
    Sys.sleep(
      0.15
    )
  }
  "Progress reported"
}

#' Error
#'
#' Tests error response handling.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_error_handling <- function() {
  stop(
    "This tool intentionally returns an error for testing"
  )
}

#' Elicitation
#'
#' Tests elicitation: asks the user for a response.
#'
#' @param message The message shown to the user.
#' @param response The user's response.
#' @mcpTool
#' @mcpReturns text
#' @mcpConfirm {message}
#' @mcpElicit response
#' @mcpType message type_string()
#' @mcpType response type_string()
#' @export
test_elicitation <- function(
  message,
  response
) {
  paste0(
    "User response: ",
    response
  )
}

#' Elicitation with defaults
#'
#' Tests elicitation with default values for every field type.
#'
#' @param name User name.
#' @param age User age.
#' @param score User score.
#' @param status User status.
#' @param verified Whether the user is verified.
#' @mcpTool
#' @mcpReturns text
#' @mcpConfirm Please review and update the form fields with defaults.
#' @mcpElicit name
#' @mcpElicit age
#' @mcpElicit score
#' @mcpElicit status
#' @mcpElicit verified
#' @mcpType name type_string(required = FALSE)
#' @mcpType age type_integer(required = FALSE)
#' @mcpType score type_number(required = FALSE)
#' @mcpType status type_enum(c("active", "inactive", "pending"), required = FALSE)
#' @mcpType verified type_boolean(required = FALSE)
#' @export
test_elicitation_sep1034_defaults <- function(
  name = "John Doe",
  age = 30L,
  score = 95.5,
  status = "active",
  verified = TRUE
) {
  "Elicitation completed"
}

#' Elicitation with enums
#'
#' Tests elicitation with single and multiple choices, titled or not.
#'
#' @param untitledSingle A choice without titles.
#' @param titledSingle A choice with titles.
#' @param legacyEnum A choice with titles in the deprecated enumNames.
#' @param untitledMulti Several choices without titles.
#' @param titledMulti Several choices with titles.
#' @mcpTool
#' @mcpReturns text
#' @mcpConfirm Please select options from the enum fields.
#' @mcpElicit untitledSingle
#' @mcpElicit titledSingle
#' @mcpElicit legacyEnum
#' @mcpElicit untitledMulti
#' @mcpElicit titledMulti
#' @mcpType untitledSingle type_enum(c("option1", "option2", "option3"))
#' @mcpType titledSingle type_enum(c("value1", "value2", "value3"), titles = c("First Option", "Second Option", "Third Option"))
#' @mcpType legacyEnum type_enum(c("opt1", "opt2", "opt3"), titles = c("Option One", "Option Two", "Option Three"), enum_names = TRUE)
#' @mcpType untitledMulti type_array(type_enum(c("option1", "option2", "option3")))
#' @mcpType titledMulti type_array(type_enum(c("value1", "value2", "value3"), titles = c("First Choice", "Second Choice", "Third Choice")))
#' @export
test_elicitation_sep1330_enums <- function(
  untitledSingle,
  titledSingle,
  legacyEnum,
  untitledMulti,
  titledMulti
) {
  "Elicitation completed"
}

#' Sampling
#'
#' Tests server-initiated sampling (LLM completion request).
#'
#' @param prompt The prompt to send to the model.
#' @param answer The text of the model.
#' @mcpTool
#' @mcpReturns text
#' @mcpType prompt type_string()
#' @mcpType answer type_string()
#' @mcpSample answer {prompt}
#' @export
test_sampling <- function(
  prompt,
  answer
) {
  paste0(
    "LLM response: ",
    answer
  )
}

asset <- function(
  name
) {
  system.file(
    "extdata",
    name,
    package = "conformance"
  )
}
