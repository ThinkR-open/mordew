#' Map of the starts of the routes
#'
#' @param value The value that route_starts returns.
#'
#' @return A leaflet map with a marker for each route.
#' @export
start_map <- function(
  value
) {
  leaflet::addCircleMarkers(
    leaflet::addTiles(
      leaflet::leaflet()
    ),
    lng = value$longitude,
    lat = value$latitude,
    label = value$route
  )
}
