#' Plan of the next run
#'
#' Plans the next run from the last five and from how the user feels. The
#' server asks the user, then asks the model of the client for the plan.
#'
#' @mcpTool
#' @mcpReturns text
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
plan_run <- function() {
  # The function runs again from its start after each answer: nothing before
  # the last ask() may change the log.
  feeling <- mordew::ask(
    feeling = mordew::input_form(
      "How are your legs today?",
      legs = mordew::type_enum(
        c(
          "fresh",
          "tired"
        )
      )
    )
  )$feeling
  if (feeling$action != "accept") {
    return(
      "No plan: the user did not answer."
    )
  }
  last <- utils::tail(
    runs(),
    5
  )
  plan <- mordew::ask(
    plan = mordew::input_sample(
      paste0(
        "Plan the next run of a runner with ",
        feeling$content$legs,
        " legs, in two sentences. Last runs: ",
        paste(
          last$type,
          last$distance_km,
          "km",
          collapse = ", "
        ),
        "."
      ),
      max_tokens = 300
    )
  )$plan
  if (!is.character(plan$content$text)) {
    stop(
      "The model of the client did not answer with a text.",
      call. = FALSE
    )
  }
  plan$content$text
}
