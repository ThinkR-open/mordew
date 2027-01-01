#' Card of a run
#'
#' Shows the run of one day: a sentence on it, a plot that places it among
#' the runs of its type, its row as CSV, and a link to the runs of its year.
#' For several runs, use get_runs.
#'
#' @param date Day of the run, as YYYY-MM-DD.
#'
#' @mcpTool
#' @mcpType date type_string(format = "date")
#' @mcpReturns content
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
show_run <- function(
  date
) {
  run <- run_of(
    date
  )
  year <- substr(
    date,
    1,
    4
  )
  list(
    mordew::content_text(
      paste0(
        run$date,
        ", ",
        run$type,
        ": ",
        run$distance_km,
        " km in ",
        run$duration_min,
        " minutes."
      )
    ),
    mordew::content_image(
      plot_run(
        run
      ),
      annotations = mordew::content_annotations(
        audience = "user",
        priority = 0.5
      )
    ),
    mordew::content_resource(
      paste0(
        "runlog://runs/",
        date
      ),
      text = paste(
        utils::capture.output(
          utils::write.csv(
            run,
            row.names = FALSE
          )
        ),
        collapse = "\n"
      ),
      mime_type = "text/csv"
    ),
    mordew::content_resource_link(
      paste0(
        "runlog://years/",
        year
      ),
      name = paste(
        "Runs of",
        year
      )
    )
  )
}

plot_run <- function(
  run
) {
  others <- runs(
    run$type
  )
  grDevices::pdf(
    NULL
  )
  on.exit(
    grDevices::dev.off()
  )
  grDevices::dev.control(
    "enable"
  )
  plot(
    others$distance_km,
    others$duration_min,
    col = "grey",
    xlab = "Distance (km)",
    ylab = "Duration (minutes)",
    main = run$date
  )
  graphics::points(
    run$distance_km,
    run$duration_min,
    pch = 19
  )
  grDevices::recordPlot()
}
