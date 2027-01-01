#' Plot of a year
#'
#' Draws the distance (km) of each month of one year as an image, or the
#' distance since January. Use it when the user asks for a plot; for the
#' numbers, use summarise_runs_by_month.
#'
#' @param year Four-digit year.
#' @param cumulative true to add up the months since January.
#'
#' @mcpTool
#' @mcpType year type_integer(min = 2024, max = 2025)
#' @mcpType cumulative type_boolean(required = FALSE)
#' @mcpHeader year Year
#' @mcpReturns image
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
plot_year <- function(
  year,
  cumulative = FALSE
) {
  plot_months(
    year,
    cumulative
  )
}
