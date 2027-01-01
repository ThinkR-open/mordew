#' Types of run
#'
#' What each type of run of the log means, one per line.
#'
#' @mcpResource runlog://types
#' @export
run_types <- function() {
  c(
    "easy: at a pace where the runner can talk",
    "long: the longest run of the week",
    "interval: fast parts, with rest between them",
    "race: a competition"
  )
}
