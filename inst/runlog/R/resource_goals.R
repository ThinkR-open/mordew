#' Goals
#'
#' The distance that the user wants to run in each year, in km. Clients can
#' follow it: set_goal tells them when it changes.
#'
#' @mcpResource runlog://goals
#' @mcpReturns json
#' @export
goals <- function() {
  goals <- read_goals()
  Map(
    list,
    year = goals$year,
    distance_km = goals$distance_km
  )
}

read_goals <- function() {
  read_log(
    "goals.csv",
    data.frame(
      year = integer(),
      distance_km = numeric()
    )
  )
}
