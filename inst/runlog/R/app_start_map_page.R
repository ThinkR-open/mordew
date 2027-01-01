#' Map of the routes
#'
#' A map of where the routes start, next to the result of route_starts. Its
#' tiles come from OpenStreetMap, which the page must be allowed to reach.
#'
#' @mcpResource ui://runlog/start_map_page
#' @mcpReturns html
#' @mcpCsp resource https://*.tile.openstreetmap.org
#' @export
start_map_page <- function() {
  mordew::widget_page()
}
