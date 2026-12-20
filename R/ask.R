#' Ask the client while a tool, a resource or a prompt runs
#'
#' `ask()` takes named requests and returns the answers of the client, by
#' name. When the client has not answered one of them yet, it stops the
#' call: the server sends the client the requests it has not answered, and
#' runs the function again from the start once it has. A 2026-07-28 client
#' gets them in an `input_required` result, with the answers so far in a
#' signed `requestState`, and calls again; for a 2025-11-25 client, the
#' server sends each request to the client, waits for the answers, then runs
#' the function again. The code before `ask()` therefore runs once per
#' round: it must not change anything.
#'
#' `input_form()` asks the user to fill a form, `input_sample()` asks the
#' model of the client for a text, `input_roots()` asks for the roots of
#' the client. `can_ask()` tells whether the client declared the capability
#' a request needs: the server must not send it otherwise.
#'
#' @param ... For `ask()`, named requests. For `input_form()`, the fields of
#'   the form, named, made by the `type_*()` functions that forms take:
#'   strings, numbers, integers, booleans and choices.
#' @param message The text shown to the user, or sent to the model.
#' @param max_tokens The most tokens the model may write.
#' @param request A request made by `input_form()`, `input_sample()` or
#'   `input_roots()`.
#'
#' @return `ask()`: the answers, a named list of the results the client
#'   sent: `action` and `content` for a form, `role`, `content` and `model`
#'   for a text of the model, `roots` for the roots. It stops when the
#'   answer to a form has no such `action`, or when the `content` of an
#'   accepted form does not fit the form. `can_ask()`: `TRUE` or `FALSE`.
#'   The others: a request.
#' @examples
#' input_form(
#'   "Which year?",
#'   year = type_integer(
#'     min = 2015
#'   )
#' )
#' input_sample(
#'   "Write one sentence about a long run."
#' )
#' input_roots()
#'
#' # In a tool: the call stops until the client has answered.
#' year_asked <- function() {
#'   answers <- ask(
#'     year = input_form(
#'       "Which year?",
#'       year = type_integer(
#'         min = 2015
#'       )
#'     )
#'   )
#'   answers$year$content$year
#' }
#' @export
ask <- function(
  ...
) {
  requests <- list(
    ...
  )
  if (
    length(requests) == 0 ||
      is.null(names(requests)) ||
      !all(nzchar(names(requests))) ||
      !all(vapply(requests, inherits, logical(1), "mordew_input"))
  ) {
    stop(
      "`ask()` takes named requests made by `input_form()`, `input_sample()` or `input_roots()`.",
      call. = FALSE
    )
  }
  remember_requests(
    requests
  )
  answers <- the$inputs$answers
  missing <- requests[!names(requests) %in% names(answers)]
  if (length(missing) > 0) {
    stop(
      structure(
        class = c(
          "mordew_input_required",
          "error",
          "condition"
        ),
        list(
          message = paste0(
            "The call needs the answers of the client to: ",
            paste(
              names(missing),
              collapse = ", "
            ),
            "."
          ),
          call = NULL,
          requests = missing
        )
      )
    )
  }
  answers <- answers[names(requests)]
  for (name in names(requests)) {
    check_answer(
      name,
      requests[[name]],
      answers[[name]]
    )
  }
  answers
}

remember_requests <- function(
  requests
) {
  if (is.null(the$inputs)) {
    return()
  }
  for (name in names(requests)) {
    asked <- the$inputs$asked[[name]]
    if (!is.null(asked) && !identical(asked, requests[[name]])) {
      stop(
        "`ask()` got the key `",
        name,
        "` for two requests: give each request its own key.",
        call. = FALSE
      )
    }
  }
  the$inputs$asked[names(requests)] <- requests
}

check_answer <- function(
  name,
  request,
  answer
) {
  if (request$method != "elicitation/create") {
    return()
  }
  if (
    !is.list(answer) ||
      !isTRUE(answer[["action"]] %in% c("accept", "decline", "cancel"))
  ) {
    stop(
      "The answer to `",
      name,
      "` is not `accept`, `decline` or `cancel`.",
      call. = FALSE
    )
  }
  if (answer[["action"]] == "accept") {
    problem <- content_problem(
      answer[["content"]],
      request$params$requestedSchema
    )
    if (!is.null(problem)) {
      stop(
        "The answer to `",
        name,
        "` does not fit its form: ",
        problem,
        call. = FALSE
      )
    }
  }
}

content_problem <- function(
  content,
  schema
) {
  if (!is.null(content) && !is_object(content)) {
    return(
      "Its content is not an object."
    )
  }
  validate_arguments(
    as.list(
      content
    ),
    schema,
    "field"
  )
}

#' @rdname ask
#' @export
input_form <- function(
  message,
  ...
) {
  fields <- list(
    ...
  )
  if (sum(nzchar(names(fields))) < length(fields)) {
    stop(
      "Every field of `input_form()` needs a name.",
      call. = FALSE
    )
  }
  for (name in names(fields)) {
    if (
      !is_form_type(
        fields[[name]]$schema
      )
    ) {
      stop(
        "`",
        name,
        "` is not a string, a number, an integer, a boolean or choices, the ",
        "only types MCP forms take.",
        call. = FALSE
      )
    }
  }
  new_input(
    "elicitation/create",
    list(
      mode = "form",
      message = message,
      requestedSchema = list(
        type = "object",
        properties = as_object(
          lapply(
            fields,
            `[[`,
            "schema"
          )
        ),
        required = as.list(
          names(fields)[vapply(
            fields,
            `[[`,
            logical(1),
            "required"
          )]
        )
      )
    )
  )
}

#' @rdname ask
#' @export
input_sample <- function(
  message,
  max_tokens = 1000
) {
  new_input(
    "sampling/createMessage",
    list(
      messages = list(
        list(
          role = "user",
          content = list(
            type = "text",
            text = message
          )
        )
      ),
      maxTokens = max_tokens
    )
  )
}

#' @rdname ask
#' @export
input_roots <- function() {
  new_input(
    "roots/list",
    empty_object()
  )
}

#' @rdname ask
#' @export
can_ask <- function(
  request
) {
  input_supported(
    request,
    the$inputs$client
  )
}

input_needed <- function(
  condition
) {
  list(
    result = list(
      resultType = "input_required",
      inputRequests = lapply(
        condition$requests,
        unclass
      )
    )
  )
}

new_input <- function(
  method,
  params
) {
  structure(
    list(
      method = method,
      params = params
    ),
    class = "mordew_input"
  )
}

input_supported <- function(
  request,
  client
) {
  switch(
    request$method,
    "elicitation/create" = form_supported(
      client
    ),
    "sampling/createMessage" = is.list(
      client[["sampling"]]
    ),
    "roots/list" = is.list(
      client[["roots"]]
    )
  )
}

unmet_needs <- function(
  requests,
  client
) {
  unmet <- Find(
    function(request) {
      !input_supported(
        request,
        client
      )
    },
    requests
  )
  if (!is.null(unmet)) {
    input_needs(
      unmet$method
    )
  }
}

input_needs <- function(
  method
) {
  switch(
    method,
    "elicitation/create" = list(
      need = "the form mode of elicitation",
      required = list(
        elicitation = list(
          form = empty_object()
        )
      )
    ),
    "sampling/createMessage" = list(
      need = "sampling",
      required = list(
        sampling = empty_object()
      )
    ),
    "roots/list" = list(
      need = "roots",
      required = list(
        roots = empty_object()
      )
    )
  )
}
