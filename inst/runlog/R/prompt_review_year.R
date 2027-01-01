#' Review a year
#'
#' Gives the model the plot of a year, and asks what it shows.
#'
#' @param year Four-digit year.
#'
#' @mcpPrompt
#' @mcpComplete year complete_years
#' @export
review_year <- function(
  year
) {
  list(
    mordew::content_image(
      plot_months(
        year
      )
    ),
    mordew::content_text(
      paste0(
        "This is the distance I ran each month of ",
        year,
        ". Which months stand out, and what should I change?"
      )
    )
  )
}
