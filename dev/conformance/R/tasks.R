#' Greet
#'
#' Greets someone, at once.
#'
#' @param name Who to greet.
#' @mcpTool
#' @mcpType name type_string()
#' @mcpReturns text
#' @export
greet <- function(
  name
) {
  paste0(
    "Hello, ",
    name,
    "!"
  )
}

#' Slow compute
#'
#' Sleeps some seconds, then answers; runs as a task.
#'
#' @param seconds How long to sleep.
#' @mcpTool
#' @mcpType seconds type_number(min = 0, required = FALSE)
#' @mcpReturns text
#' @mcpTask optional
#' @export
slow_compute <- function(
  seconds = 1
) {
  Sys.sleep(
    seconds
  )
  paste(
    "Computed after",
    seconds,
    "seconds."
  )
}

#' Failing job
#'
#' Fails with a tool error after a second; must run as a task.
#'
#' @mcpTool
#' @mcpReturns text
#' @mcpTask required
#' @export
failing_job <- function() {
  Sys.sleep(
    1
  )
  stop(
    "The job failed."
  )
}

#' Protocol error job
#'
#' Needs a web page, so a client that cannot open one gets a protocol
#' error; runs as a task.
#'
#' @mcpTool
#' @mcpReturns text
#' @mcpTask optional
#' @export
protocol_error_job <- function() {
  mordew::elicit_url(
    "https://example.com/protocol-error",
    "Open this page.",
    "protocol-error"
  )
}

#' Confirm delete
#'
#' Asks the user to confirm while it runs as a task.
#'
#' @param filename The file to delete.
#' @mcpTool
#' @mcpType filename type_string()
#' @mcpReturns text
#' @mcpTask optional
#' @export
confirm_delete <- function(
  filename
) {
  answers <- mordew::ask(
    confirm = mordew::input_form(
      paste0(
        "Delete ",
        filename,
        "?"
      ),
      confirm = mordew::type_boolean()
    )
  )
  paste(
    if (isTRUE(answers$confirm$content$confirm)) "Deleted" else "Kept",
    filename
  )
}

#' Multiple inputs
#'
#' Asks two questions at once while it runs as a task.
#'
#' @mcpTool
#' @mcpReturns text
#' @mcpTask optional
#' @export
multi_input <- function() {
  answers <- mordew::ask(
    first = name_form(
      "First name?"
    ),
    second = name_form(
      "Second name?"
    )
  )
  paste(
    answers$first$content$name,
    answers$second$content$name
  )
}

#' Tool with task
#'
#' Asks the name of the user, then runs as a task.
#'
#' @param name The name of the user.
#' @mcpTool
#' @mcpType name type_string()
#' @mcpReturns text
#' @mcpTask required
#' @mcpConfirm What is your name?
#' @mcpElicit name
#' @export
test_tool_with_task <- function(
  name
) {
  paste0(
    "Hello, ",
    name,
    "!"
  )
}
