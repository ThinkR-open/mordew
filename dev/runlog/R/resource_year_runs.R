#' Runs of a year
#'
#' The runs of one year, newest first, 400 at most.
#'
#' @param year Four-digit year.
#'
#' @mcpResource runlog://years/{year}
#' @mcpComplete year complete_years
#' @mcpReturns table
#' @mcpLimit rows 400
#' @export
year_runs <- function(
  year
) {
  # A variable of a URI is a text that comes from the client.
  if (!year %in% years()) {
    stop(
      "No run in ",
      year,
      ".",
      call. = FALSE
    )
  }
  get_runs(
    year
  )
}

years <- function() {
  sort(
    unique(
      substr(
        runs()$date,
        1,
        4
      )
    )
  )
}

complete_years <- function(
  value,
  context
) {
  years <- years()
  years[startsWith(
    years,
    value
  )]
}
