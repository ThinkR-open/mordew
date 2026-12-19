#' Title of the page
#'
#' What the page shows, next to the result of which tool.
#'
#' @mcpResource ui://mordewexample/mordewapp
#' @mcpReturns html
#' @export
mordewapp <- function() {
  readLines(
    system.file(
      "app",
      "mordewapp.html",
      package = "mordewexample"
    )
  )
}
