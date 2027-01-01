#' Note on a run
#'
#' Adds to the run of one day a note that cheers the runner up. The server
#' asks the model of the client to write it.
#'
#' @param date Day of the run, as YYYY-MM-DD.
#' @param note Text of the note.
#'
#' @mcpTool
#' @mcpType date type_string(format = "date")
#' @mcpType note type_string()
#' @mcpReturns text
#' @mcpSample note Write one sentence that cheers up a runner, for the run of {date}.
#' @mcpNonDestructive
#' @mcpClosedWorld
#' @export
add_note <- function(
  date,
  note
) {
  run_of(
    date
  )
  write_log(
    rbind(
      notes(),
      data.frame(
        date = date,
        note = note
      )
    ),
    "notes.csv"
  )
  paste(
    "Note added:",
    note
  )
}

notes <- function() {
  read_log(
    "notes.csv",
    data.frame(
      date = character(),
      note = character()
    )
  )
}
