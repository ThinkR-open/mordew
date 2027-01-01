#' Year chart
#'
#' The distance of each month of a year, next to the result of show_year. A
#' button copies the numbers, which needs the permission of the client.
#'
#' @mcpResource ui://runlog/year_chart
#' @mcpReturns html
#' @mcpPermission clipboardWrite
#' @mcpBorder true
#' @export
year_chart <- function() {
  readLines(
    system.file(
      "app",
      "year_chart.html",
      package = "runlog"
    )
  )
}
