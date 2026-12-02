#' Describe a tool call
#'
#' Describes a call the model is expected to make in an eval case.
#'
#' @param tool Name of the tool.
#' @param ... Arguments of the call, named: the model must pass exactly
#'   these. Wrap a value in [partial()] to accept part of it.
#'
#' @return A list with elements `tool` and `args`.
#'
#' @export
tool_call <- function(
  tool,
  ...
) {
  args <- list(
    ...
  )
  if (
    length(args) > 0 &&
      (is.null(names(args)) || !all(nzchar(names(args))))
  ) {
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
