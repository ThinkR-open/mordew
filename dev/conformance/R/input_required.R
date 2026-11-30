name_form <- function(
  message = "What is your name?"
) {
  mordew::input_form(
    message,
    name = mordew::type_string()
  )
}

confirm_form <- function() {
  mordew::input_form(
    "Please confirm",
    ok = mordew::type_boolean()
  )
}

#' Input required: elicitation
#'
#' Asks the user for their name, then greets them.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_elicitation <- function() {
  answers <- mordew::ask(
    user_name = name_form()
  )
  paste0(
    "Hello, ",
    answers$user_name$content$name,
    "!"
  )
}

#' Input required: sampling
#'
#' Asks the model of the client a question.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_sampling <- function() {
  answers <- mordew::ask(
    capital_question = mordew::input_sample(
      "What is the capital of France?",
      max_tokens = 100
    )
  )
  paste0(
    "Sampling result: ",
    answers$capital_question$content$text
  )
}

#' Input required: roots
#'
#' Asks the client for its roots.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_list_roots <- function() {
  answers <- mordew::ask(
    client_roots = mordew::input_roots()
  )
  paste0(
    "Found ",
    length(
      answers$client_roots$roots
    ),
    " root(s)"
  )
}

#' Input required: request state
#'
#' Asks for a confirmation, kept in the request state.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_request_state <- function() {
  mordew::ask(
    confirm = confirm_form()
  )
  "state-ok: requestState validated"
}

#' Input required: multiple inputs
#'
#' Asks for a name, a greeting and the roots at once.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_multiple_inputs <- function() {
  answers <- mordew::ask(
    user_name = name_form(),
    greeting = mordew::input_sample(
      "Generate a greeting",
      max_tokens = 50
    ),
    client_roots = mordew::input_roots()
  )
  paste0(
    "Name: ",
    answers$user_name$content$name,
    "; Greeting: ",
    answers$greeting$content$text,
    "; Roots: ",
    length(
      answers$client_roots$roots
    )
  )
}

#' Input required: multi round
#'
#' Asks for a name, then for a colour.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_multi_round <- function() {
  first <- mordew::ask(
    step1 = name_form(
      "Step 1: What is your name?"
    )
  )
  second <- mordew::ask(
    step2 = mordew::input_form(
      "Step 2: What is your favorite color?",
      color = mordew::type_string()
    )
  )
  paste0(
    "Multi-round complete for ",
    first$step1$content$name,
    " who likes ",
    second$step2$content$color
  )
}

#' Input required: tampered state
#'
#' Asks for a confirmation, kept in a signed request state.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_tampered_state <- function() {
  mordew::ask(
    confirm = confirm_form()
  )
  "integrity-ok: state verified"
}

#' Input required: capabilities
#'
#' Asks only what the client declared it can answer.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_input_required_result_capabilities <- function() {
  requests <- Filter(
    mordew::can_ask,
    list(
      user_name = name_form(),
      greeting = mordew::input_sample(
        "Generate a greeting",
        max_tokens = 50
      )
    )
  )
  if (length(requests) == 0) {
    return(
      "No supported capabilities declared"
    )
  }
  do.call(
    mordew::ask,
    requests
  )
  "Capabilities respected"
}

#' Input required: prompt
#'
#' A prompt that asks the user for its context.
#'
#' @mcpPrompt
test_input_required_result_prompt <- function() {
  answers <- mordew::ask(
    user_context = mordew::input_form(
      "What context should the prompt use?",
      context = mordew::type_string()
    )
  )
  paste(
    "Prompt with context:",
    answers$user_context$content$context
  )
}

#' Missing capability
#'
#' Needs the model of the client, so a client without sampling gets -32021.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_missing_capability <- function() {
  mordew::ask(
    hello = mordew::input_sample(
      "Say hello."
    )
  )
  "Success"
}

#' Streaming
#'
#' Reports its progress, then answers.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_streaming_elicitation <- function() {
  mordew::report_progress(
    50,
    100
  )
  "Streaming complete"
}

#' Logging
#'
#' Logs a message, which the client gets only when it asks for a level.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
test_logging_tool <- function() {
  mordew::log_message(
    "Logging evaluated",
    "info"
  )
  "Logging evaluated"
}
