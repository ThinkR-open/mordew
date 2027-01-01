#' Plot of the last year
#'
#' The distance of each month of the last year of the log, as an image.
#'
#' @mcpResource runlog://plot
#' @mcpReturns image
#' @export
months_plot <- function() {
  plot_months(
    max(
      years()
    )
  )
}
