#' Runs between two dates
#'
#' Returns the first 20 runs from one day to another, oldest first: date
#' (YYYY-MM-DD), type, distance (km) and duration (minutes). Give at least
#' one of the two days. For the runs of a whole year, use get_runs.
#'
#' @param from First day, as YYYY-MM-DD.
#' @param to Last day, as YYYY-MM-DD.
#'
#' @mcpTool
#' @mcpType from type_string(format = "date", required = FALSE)
#' @mcpType to type_string(format = "date", required = FALSE)
#' @mcpSchema list(anyOf = list(list(required = list("from")), list(required = list("to"))))
#' @mcpReturns table
#' @mcpLimit rows 20
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
runs_between <- function(
  from = NULL,
  to = NULL
) {
  # The server sends @mcpSchema to the client, and does not check it.
  if (is.null(from) && is.null(to)) {
    stop(
      "Give `from`, `to` or both.",
      call. = FALSE
    )
  }
  runs <- runs()
  if (!is.null(from)) {
    runs <- runs[runs$date >= from, ]
  }
  if (!is.null(to)) {
    runs <- runs[runs$date <= to, ]
  }
  runs[
    order(
      runs$date
    ),
  ]
}
