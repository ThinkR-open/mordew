#' Data of the chart of a year
#'
#' Returns the distance (km) of each month of one year to the page of
#' show_year, which calls it when the user picks another year.
#'
#' @param year Four-digit year.
#'
#' @mcpTool
#' @mcpType year type_integer(min = 2024, max = 2025)
#' @mcpReturns json
#' @mcpOutput type_object(year = type_integer(), months = type_array(type_number()))
#' @mcpVisibility app
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
year_data <- function(
  year
) {
  show_year(
    year
  )
}
