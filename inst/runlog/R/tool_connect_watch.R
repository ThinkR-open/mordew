#' Connect a watch
#'
#' Connects the watch of the user to the log. The user signs in on a web
#' page: never ask for their password.
#'
#' @mcpTool
#' @mcpReturns text
#' @mcpNonDestructive
#' @mcpIdempotent
#' @export
connect_watch <- function() {
  # The page, which this example does not have, would write this file.
  if (!file.exists(log_file("watch.csv"))) {
    mordew::elicit_url(
      "https://runlog.example/watch",
      "Sign in to connect your watch."
    )
  }
  "The watch is connected."
}
