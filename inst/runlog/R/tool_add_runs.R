#' Add runs
#'
#' Adds runs to the log, and returns how many. Use it when the user gives
#' runs to record, with the date, type, distance and duration of each.
#'
#' @param runs Runs to add, from 1 to 50.
#'
#' @mcpTool
#' @mcpType runs type_array(type_object(date = type_string(format = "date", description = "Day of the run, as YYYY-MM-DD"), type = type_enum(c("easy", "long", "interval", "race")), distance_km = type_number(min = 0.1, max = 300), duration_min = type_number(min = 1, max = 3000)), min_items = 1, max_items = 50)
#' @mcpReturns text
#' @mcpNonDestructive
#' @mcpClosedWorld
#' @export
add_runs <- function(
  runs
) {
  added <- do.call(
    rbind,
    lapply(
      runs,
      as.data.frame
    )
  )
  write_runs(
    rbind(
      runs(),
      added[c(
        "date",
        "type",
        "distance_km",
        "duration_min"
      )]
    ),
    added$date
  )
  paste(
    nrow(
      added
    ),
    "runs added."
  )
}

# The clients that follow the runs of a year hear that they changed.
write_runs <- function(
  runs,
  dates
) {
  write_log(
    runs[
      order(
        runs$date
      ),
    ],
    "runs.csv"
  )
  for (year in unique(substr(dates, 1, 4))) {
    mordew::notify_resource_updated(
      paste0(
        "runlog://years/",
        year
      )
    )
  }
}
