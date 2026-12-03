#' The folder of the package being developed
#'
#' Gives the default `mordew_wd` of the functions that write or read the
#' package being developed, such as [add_tool()] or [run_evals()]: the
#' `mordew.wd` option when it is set, the working directory otherwise. Set
#' the option to work on a package from another folder, as
#' `options(mordew.wd = "runlog")`.
#'
#' @return The path of the package, as a string.
#' @examples
#' get_mordew_wd()
#' old <- options(
#'   mordew.wd = "runlog"
#' )
#' get_mordew_wd()
#' options(
#'   old
#' )
#' @export
get_mordew_wd <- function() {
  getOption(
    "mordew.wd",
    "."
  )
}
