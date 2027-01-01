#' Review a run
#'
#' Asks the model for a review of one run, compared with the others of its
#' type.
#'
#' @param year Four-digit year of the run.
#' @param date Day of the run, as YYYY-MM-DD.
#'
#' @mcpPrompt
#' @mcpComplete year complete_years
#' @mcpComplete date complete_dates
#' @export
review_run <- function(
  year,
  date
) {
  gsub(
    "{date}",
    date,
    readLines(
      system.file(
        "mordew",
        "prompts",
        "review_run.md",
        package = "runlog"
      )
    ),
    fixed = TRUE
  )
}

# `context` holds the year, once the user has given it.
complete_dates <- function(
  value,
  context
) {
  dates <- rev(
    runs()$date
  )
  dates[
    startsWith(
      dates,
      value
    ) &
      startsWith(
        dates,
        c(
          context$year,
          ""
        )[[1]]
      )
  ]
}
