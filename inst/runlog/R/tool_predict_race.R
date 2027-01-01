#' Prediction of a race
#'
#' Predicts the time of a race from the past races of the user, drawn again
#' 1000 times: the median, and the range that holds 90% of the draws, in
#' minutes. For past races, use get_runs or fastest_runs.
#'
#' @param distance_km Distance of the race to predict, in km.
#'
#' @mcpTool
#' @mcpType distance_km type_number(min = 1, max = 100)
#' @mcpReturns text
#' @mcpTask optional
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
predict_race <- function(
  distance_km
) {
  races <- runs(
    "race"
  )
  # The trace of the client, when it sends one, tells its log from others.
  mordew::log_message(
    list(
      races = nrow(
        races
      ),
      traceparent = mordew::trace_context()$traceparent
    )
  )
  # Riegel's formula: the time grows as the distance to the power 1.06.
  times <- races$duration_min * (distance_km / races$distance_km)^1.06
  draws <- numeric()
  for (step in 1:10) {
    draws <- c(
      draws,
      replicate(
        100,
        stats::median(
          sample(
            times,
            replace = TRUE
          )
        )
      )
    )
    mordew::report_progress(
      step,
      total = 10,
      message = paste(
        length(
          draws
        ),
        "draws"
      )
    )
  }
  range <- round(
    stats::quantile(
      draws,
      c(
        0.5,
        0.05,
        0.95
      )
    )
  )
  paste0(
    distance_km,
    " km in ",
    range[[1]],
    " minutes, between ",
    range[[2]],
    " and ",
    range[[3]],
    "."
  )
}
