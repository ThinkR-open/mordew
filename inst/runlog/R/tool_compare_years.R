#' Change between two years
#'
#' Returns how much changed from one year to another, as three numbers:
#' number of runs, distance (km) and duration (hours). Positive when the
#' second year has more. For the totals of one year, use summarise_runs.
#'
#' @param from Four-digit year to start from.
#' @param to Four-digit year to compare with it.
#'
#' @mcpTool
#' @mcpType from type_integer(min = 2024, max = 2025)
#' @mcpType to type_integer(min = 2024, max = 2025)
#' @mcpReturns json
#' @mcpOutput type_object(runs = type_integer(), distance_km = type_number(), hours = type_number())
#' @mcpIcon inst/icons/run.svg mimeType=image/svg+xml sizes=any
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
compare_years <- function(
  from,
  to
) {
  before <- get_runs(
    from
  )
  after <- get_runs(
    to
  )
  list(
    runs = nrow(after) - nrow(before),
    distance_km = sum(after$distance_km) - sum(before$distance_km),
    hours = (sum(after$duration_min) - sum(before$duration_min)) / 60
  )
}
