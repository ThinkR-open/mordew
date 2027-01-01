#' Starts of the routes
#'
#' Returns where the usual routes of the user start: name, distance (km),
#' longitude and latitude. Clients that can show it get a map.
#'
#' @mcpTool
#' @mcpReturns table
#' @mcpApp ui://runlog/start_map_page
#' @mcpWidget start_map
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
route_starts <- function() {
  utils::read.csv(
    system.file(
      "extdata",
      "routes.csv",
      package = "runlog"
    )
  )
}
