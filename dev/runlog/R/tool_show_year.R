#' Chart of a year
#'
#' Shows the user an interactive chart of the distance (km) of each month of
#' one year, where they can pick another year. Use it only when the user
#' asks for an interactive chart; for an image, use plot_year.
#'
#' @param year Four-digit year.
#'
#' @mcpTool
#' @mcpType year type_integer(min = 2024, max = 2025)
#' @mcpReturns json
#' @mcpOutput type_object(year = type_integer(), months = type_array(type_number()))
#' @mcpApp ui://runlog/year_chart
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
show_year <- function(
  year
) {
  list(
    year = year,
    months = round(
      month_distances(
        year
      ),
      1
    )
  )
}
