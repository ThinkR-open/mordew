#' Describe an eval case
#'
#' Describes a question to ask the model and the answers to accept.
#'
#' @param question Question to ask the model.
#' @param ... Answers to accept, each a [tool_call()], or a list of
#'   [tool_call()] when the answer takes several calls, in any order and
#'   among others. With no answer, the model must call no tool; `list()`
#'   is the answer that takes no call, to accept among others.
#'
#' @return A list with elements `question` and `answers`.
#'
#' @examples
#' eval_case(
#'   "Show me my long runs in 2024.",
#'   tool_call(
#'     "get_runs",
#'     year = 2024,
#'     type = "long"
#'   )
#' )
#' @export
eval_case <- function(
  question,
  ...
) {
  list(
    question = question,
    answers = lapply(
      list(
        ...
      ),
      function(answer) {
        if (!is.list(answer)) {
          stop(
            "The answers of `eval_case()` are `tool_call()`s, or lists of them.",
            call. = FALSE
          )
        }
        if (is.null(answer$tool)) {
          return(
            answer
          )
        }
        list(
          answer
        )
      }
    )
  )
}
