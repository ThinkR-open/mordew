prompt_entry <- function(
  block
) {
  fun <- block_fun(
    block,
    "prompt"
  )
  params <- formals(
    block$object$value
  )
  entry <- list(
    fun = fun,
    prompt = list(
      name = fun,
      title = required_tag(
        block,
        fun,
        "title",
        "clients show it to users."
      ),
      description = required_tag(
        block,
        fun,
        "description",
        "clients show it to users to pick the prompt."
      ),
      arguments = unname(
        Map(
          function(param, required) {
            list(
              name = param,
              description = param_description(
                block,
                fun,
                param
              ),
              required = required
            )
          },
          names(
            params
          ),
          missing_defaults(
            params
          )
        )
      )
    )
  )
  entry$prompt$icons <- icons(
    block,
    fun
  )
  entry$complete <- completions(
    block,
    fun,
    names(
      params
    )
  )
  entry
}
