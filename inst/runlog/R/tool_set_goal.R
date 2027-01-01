#' Goal of a year
#'
#' Sets the distance that the user wants to run in a year, in place of the
#' goal the year had.
#'
#' @param year Four-digit year.
#' @param distance_km Distance to run in the year, in km.
#'
#' @mcpTool
#' @mcpType year type_integer(min = 2024, max = 2100)
#' @mcpType distance_km type_number(min = 1, max = 20000)
#' @mcpReturns text
#' @mcpNonDestructive
#' @mcpIdempotent
#' @mcpClosedWorld
#' @export
set_goal <- function(
  year,
  distance_km
) {
  others <- read_goals()
  write_log(
    rbind(
      others[others$year != year, ],
      data.frame(
        year = year,
        distance_km = distance_km
      )
    ),
    "goals.csv"
  )
  mordew::notify_resource_updated(
    "runlog://goals"
  )
  paste0(
    "Goal of ",
    year,
    ": ",
    distance_km,
    " km."
  )
}
