#' Delete a run
#'
#' Deletes the run of one day from the log. The server asks the user to
#' confirm, and why.
#'
#' @param date Day of the run, as YYYY-MM-DD.
#' @param reason Why the run is deleted.
#'
#' @mcpTool
#' @mcpType date type_string(format = "date")
#' @mcpType reason type_string(max_length = 200)
#' @mcpReturns text
#' @mcpConfirm Delete the run of {date}?
#' @mcpElicit reason
#' @mcpClosedWorld
#' @export
delete_run <- function(
  date,
  reason
) {
  run_of(
    date
  )
  runs <- runs()
  write_runs(
    runs[runs$date != date, ],
    date
  )
  paste0(
    "Run of ",
    date,
    " deleted: ",
    reason
  )
}
