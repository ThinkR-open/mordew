runs <- function(
  type = NULL
) {
  runs <- read_log(
    "runs.csv",
    utils::read.csv(
      system.file(
        "extdata",
        "runs.csv",
        package = "runlog"
      )
    )
  )
  if (!is.null(type)) {
    runs <- runs[runs$type == type, ]
  }
  runs
}

run_of <- function(
  date
) {
  run <- runs()
  run <- run[run$date == date, ]
  if (nrow(run) == 0) {
    stop(
      "No run on ",
      date,
      ".",
      call. = FALSE
    )
  }
  run
}

totals <- function(
  runs,
  by
) {
  totals <- stats::aggregate(
    cbind(
      runs = 1,
      distance_km = runs$distance_km,
      hours = runs$duration_min / 60
    ),
    by,
    sum
  )
  totals$hours <- round(
    totals$hours,
    1
  )
  totals
}

month_distances <- function(
  year
) {
  runs <- get_runs(
    year
  )
  month <- factor(
    as.integer(
      substr(
        runs$date,
        6,
        7
      )
    ),
    1:12
  )
  as.vector(
    tapply(
      runs$distance_km,
      month,
      sum,
      default = 0
    )
  )
}
