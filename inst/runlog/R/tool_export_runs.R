#' Export the runs of a year
#'
#' Writes the runs of one year as runlog-<year>.csv in the folder that the
#' user opened in the client, and returns the path of the file. It never
#' replaces a file.
#'
#' @param year Four-digit year.
#'
#' @mcpTool
#' @mcpType year type_integer(min = 2024, max = 2025)
#' @mcpReturns text
#' @mcpNonDestructive
#' @mcpClosedWorld
#' @export
export_runs <- function(
  year
) {
  file <- file.path(
    client_folder(),
    paste0(
      "runlog-",
      year,
      ".csv"
    )
  )
  if (file.exists(file)) {
    stop(
      file,
      " already exists.",
      call. = FALSE
    )
  }
  utils::write.csv(
    get_runs(
      year
    ),
    file,
    row.names = FALSE
  )
  file
}

client_folder <- function() {
  request <- mordew::input_roots()
  uris <- if (mordew::can_ask(request)) {
    vapply(
      mordew::ask(
        roots = request
      )$roots$roots,
      `[[`,
      character(1),
      "uri"
    )
  }
  # A root can be any URI, and comes unchecked.
  folders <- utils::URLdecode(
    sub(
      "^file://(/(?=[A-Za-z]:))?",
      "",
      grep(
        "^file://",
        uris,
        value = TRUE
      ),
      perl = TRUE
    )
  )
  folders <- folders[dir.exists(folders)]
  if (length(folders) == 0) {
    stop(
      "The client gives no folder to write in.",
      call. = FALSE
    )
  }
  folders[[1]]
}
