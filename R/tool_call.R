#' Describe a tool call
#'
#' Describes a call the model is expected to make in an eval case.
#'
#' @param ... The name of the tool, first and without a name, then the
#'   arguments of the call, named: the model must pass exactly these. Wrap
#'   a value in [partial()] to accept part of it.
#'
#' @return A list with elements `tool` and `args`.
#'
#' @examples
#' tool_call(
#'   "get_runs",
#'   year = 2024,
#'   type = "long"
#' )
#' @export
tool_call <- function(
  ...
) {
  args <- list(
    ...
  )
  names <- names(
    args
  )
  if (is.null(names)) {
    names <- rep(
      "",
      length(args)
    )
  }
  first <- c(
    which(names == ""),
    which(names == "tool")
  )[1]
  if (is.na(first) || !is_string(args[[first]])) {
    stop(
      "`tool_call()` takes the name of a tool first.",
      call. = FALSE
    )
  }
  tool <- args[[first]]
  args <- args[-first]
  if (!all(nzchar(names[-first]))) {
    stop(
      "The arguments of `tool_call()` are named.",
      call. = FALSE
    )
  }
  list(
    tool = tool,
    args = args
  )
}
