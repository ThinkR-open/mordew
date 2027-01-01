plot_months <- function(
  year,
  cumulative = FALSE
) {
  distances <- month_distances(
    year
  )
  if (cumulative) {
    distances <- cumsum(
      distances
    )
  }
  grDevices::pdf(
    NULL
  )
  on.exit(
    grDevices::dev.off()
  )
  grDevices::dev.control(
    "enable"
  )
  graphics::barplot(
    distances,
    names.arg = month.abb,
    main = year,
    ylab = "Distance (km)"
  )
  grDevices::recordPlot()
}
