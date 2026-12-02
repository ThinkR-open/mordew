#' Ask the user to open a web page before the call can go on
#'
#' Stops the call of a tool, a resource or a prompt with the error that the
#' MCP specification names `URLElicitationRequiredError` (-32042): the
#' client shows the user `message` and offers to open `url`, where the user
#' gives what a form must never ask, such as a password, an API key or a
#' payment, or authorizes a third-party service. The client then calls
#' again. The page belongs to the package: it must check that the user who
#' opens it is the one who made the call, and keep what it receives on the
#' server, out of the client. A client that cannot open a page gets an
#' error saying so. Over HTTP, once the user is done, the server of the
#' page can send `{"elicitationId": id}` in a POST to
#' `/elicitation/complete` on the MCP server, with its token if it has one:
#' the client that got `id` is then told with
#' `notifications/elicitation/complete`, and can call again by itself.
#' A 2026-07-28 client gets instead a result that asks for the page, under
#' `id`, and calls again once the user is done or declined: the function
#' runs again, and calls `elicit_url()` again as long as the page has not
#' received what it needs.
#'
#' @param url The `http` or `https` URL of the page, without credentials or
#'   personal data in it. Use `https` outside development.
#' @param message A sentence telling the user why the page must be opened.
#' @param id The ID of this elicitation, unique, which the page uses to
#'   find the call it completes.
#'
#' @return Does not return: it signals an error.
#' @examples
#' # In a tool: the call stops, and the client offers the page to the user.
#' connect_account <- function() {
#'   elicit_url(
#'     "https://runlog.example/connect",
#'     "Connect your running account.",
#'     "connect-1"
#'   )
#' }
#' @export
elicit_url <- function(
  url,
  message,
  id
) {
  if (!is_string(url) || !grepl("^https?://[^[:space:]]+$", url)) {
    stop(
      "`url` must be an http or https URL.",
      call. = FALSE
    )
  }
  if (grepl("^https?://[^/?#]*@", url)) {
    stop(
      "`url` must not carry credentials.",
      call. = FALSE
    )
  }
  if (!is_string(message)) {
    stop(
      "`message` must be a string.",
      call. = FALSE
    )
  }
  if (!is_string(id) || !nzchar(id)) {
    stop(
      "`id` must be a non-empty string.",
      call. = FALSE
    )
  }
  stop(
    structure(
      class = c(
        "mordew_url_elicitation",
        "error",
        "condition"
      ),
      list(
        message = message,
        call = NULL,
        elicitation = list(
          mode = "url",
          elicitationId = id,
          url = url,
          message = message
        )
      )
    )
  )
}

is_string <- function(
  x
) {
  is.character(x) && length(x) == 1 && !is.na(x)
}

url_required <- function(
  condition
) {
  list(
    error = list(
      code = -32042,
      message = "This request requires more information.",
      data = list(
        elicitations = list(
          condition$elicitation
        )
      )
    )
  )
}

elicitation_question <- function(
  front,
  message
) {
  params <- message[["params"]]
  if (!identical(message[["method"]], "tools/call") || !is.list(params)) {
    return(
      NULL
    )
  }
  entry <- entry_of(
    front$registry,
    params[["name"]]
  )
  arguments <- as.list(
    params[["arguments"]]
  )
  valid <- !is.null(entry$elicit) &&
    (length(arguments) == 0 || !is.null(names(arguments))) &&
    tryCatch(
      {
        validate_arguments(
          arguments,
          entry$tool$inputSchema
        )
        TRUE
      },
      error = function(error) {
        FALSE
      }
    )
  if (valid) {
    ask <- if (is.null(entry$elicit$method)) form_question else sample_question
    c(
      list(
        tool = params[["name"]]
      ),
      ask(
        fill_arguments(
          entry$elicit$message,
          arguments
        ),
        entry$elicit$requestedSchema
      )
    )
  }
}

form_question <- function(
  message,
  schema
) {
  c(
    list(
      method = "elicitation/create",
      params = list(
        mode = "form",
        message = message,
        requestedSchema = schema
      ),
      supported = form_supported,
      refusal = "asks the user before it runs, and the client cannot ask.",
      outcome = function(answer) {
        answer_outcome(
          answer,
          schema
        )
      }
    ),
    input_needs(
      "elicitation/create"
    )
  )
}

sample_question <- function(
  message,
  schema
) {
  request <- input_sample(
    message
  )
  c(
    unclass(
      request
    ),
    list(
      supported = function(client) {
        input_supported(
          request,
          client
        )
      },
      refusal = "asks the model of the client before it runs, and the client cannot sample.",
      outcome = function(answer) {
        sample_outcome(
          answer,
          schema
        )
      }
    ),
    input_needs(
      request$method
    )
  )
}

sample_outcome <- function(
  answer,
  schema
) {
  name <- names(
    schema$properties
  )
  if (!is.null(answer$error)) {
    return(
      paste0(
        "The client could not ask the model: ",
        answer$error$message
      )
    )
  }
  content <- answer$result$content
  text <- unlist(
    lapply(
      if (is.null(names(content))) content else list(content),
      function(block) {
        if (identical(block$type, "text")) block$text
      }
    )
  )
  if (!is.character(text)) {
    return(
      "The model of the client answered without text."
    )
  }
  content <- stats::setNames(
    list(
      paste(
        text,
        collapse = "\n"
      )
    ),
    name
  )
  problem <- fit_problem(
    content,
    schema
  )
  if (!is.null(problem)) {
    return(
      paste0(
        "The text of the model does not fit `",
        name,
        "`: ",
        problem
      )
    )
  }
  list(
    content = content
  )
}

fit_problem <- function(
  content,
  schema
) {
  tryCatch(
    {
      validate_arguments(
        content,
        schema,
        "field"
      )
      NULL
    },
    error = conditionMessage
  )
}

fill_arguments <- function(
  template,
  arguments
) {
  found <- gregexpr(
    "[{][A-Za-z0-9._]+[}]",
    template
  )
  regmatches(template, found) <- list(
    vapply(
      placeholders(
        template
      ),
      function(name) {
        value <- arguments[[name]]
        if (is.list(value) && !is.null(names(value))) {
          as.character(
            json_line(
              value
            )
          )
        } else {
          paste(
            unlist(
              value
            ),
            collapse = ", "
          )
        }
      },
      ""
    )
  )
  sanitize_text(
    template
  )
}

ask_user <- function(
  front,
  peer,
  call,
  question,
  message,
  then
) {
  if (
    !question$supported(
      peer$client
    )
  ) {
    return(
      rpc_response(
        message[["id"]],
        list(
          result = error_result(
            paste0(
              "The tool `",
              question$tool,
              "` ",
              question$refusal
            )
          )
        )
      )
    )
  }
  id <- paste0(
    "mordew-",
    nanonext::random(
      8
    )
  )
  answered <- promises::promise(
    function(resolve, reject) {
      front$elicitations[[id]] <- list(
        scope = peer$scope,
        resolve = resolve
      )
      call$cancel <- function() {
        front$elicitations[[id]] <- NULL
        call$close()
        peer$send(
          list(
            jsonrpc = "2.0",
            method = "notifications/cancelled",
            params = list(
              requestId = id,
              reason = "The tool call was cancelled."
            )
          )
        )
        resolve(
          NULL
        )
      }
    }
  )
  call$open()
  peer$send(
    list(
      jsonrpc = "2.0",
      id = id,
      method = question$method,
      params = question$params
    )
  )
  promises::then(
    answered,
    function(answer) {
      if (is.null(answer)) {
        return()
      }
      follow_answer(
        answer,
        question,
        message,
        call,
        then
      )
    }
  )
}

ask_in_result <- function(
  call,
  question,
  message,
  then
) {
  answer <- message[["params"]][["inputResponses"]][["mordew-question"]]
  if (!is.null(answer)) {
    return(
      follow_answer(
        list(
          result = answer
        ),
        question,
        message,
        call,
        then
      )
    )
  }
  rpc_response(
    message[["id"]],
    if (
      !question$supported(
        call$client
      )
    ) {
      missing_capability(
        question$need,
        question$required
      )
    } else {
      input_required(
        "mordew-question",
        question$params,
        question$method
      )
    }
  )
}

follow_answer <- function(
  answer,
  question,
  message,
  call,
  then
) {
  outcome <- question$outcome(
    answer
  )
  if (is.character(outcome)) {
    call$close()
    return(
      rpc_response(
        message[["id"]],
        list(
          result = error_result(
            outcome
          )
        )
      )
    )
  }
  call$elicited <- outcome$content
  then()
}

answer_outcome <- function(
  answer,
  schema
) {
  if (!is.null(answer$error)) {
    return(
      paste0(
        "The client could not ask the user: ",
        answer$error$message
      )
    )
  }
  action <- answer$result$action
  if (identical(action, "decline")) {
    return(
      "The user declined to run the tool."
    )
  }
  if (!identical(action, "accept")) {
    return(
      "The user dismissed the question, so the tool did not run."
    )
  }
  content <- as.list(
    answer$result$content
  )
  problem <- fit_problem(
    content,
    schema
  )
  if (!is.null(problem)) {
    return(
      paste0(
        "The answer of the user does not fit the form: ",
        problem
      )
    )
  }
  list(
    content = content
  )
}

is_answer <- function(
  message
) {
  is.list(message) &&
    is.null(message[["method"]]) &&
    !is.null(message[["id"]]) &&
    (!is.null(message[["result"]]) || !is.null(message[["error"]]))
}

answer_elicitation <- function(
  front,
  peer,
  message
) {
  id <- message[["id"]]
  pending <- if (is_string(id)) front$elicitations[[id]]
  if (!is.null(pending) && identical(pending$scope, peer$scope)) {
    front$elicitations[[id]] <- NULL
    pending$resolve(
      message
    )
  }
  NULL
}

form_supported <- function(
  client
) {
  elicitation <- client[["elicitation"]]
  is.list(elicitation) &&
    (length(elicitation) == 0 || !is.null(elicitation[["form"]]))
}

url_supported <- function(
  client
) {
  elicitation <- client[["elicitation"]]
  is.list(elicitation) && !is.null(elicitation[["url"]])
}

keep_elicitations <- function(
  response,
  session
) {
  if (isTRUE(response$error$code == -32042)) {
    session$elicitations <- union(
      session$elicitations,
      vapply(
        response$error$data$elicitations,
        function(elicitation) {
          elicitation$elicitationId
        },
        character(1)
      )
    )
  }
  response
}

complete_elicitation <- function(
  front,
  body
) {
  sent <- json_message(
    body
  )
  id <- if (is.list(sent)) sent[["elicitationId"]]
  if (!is_string(id)) {
    return(
      http_response(
        400L
      )
    )
  }
  sessions <- Filter(
    function(session) {
      id %in% session$elicitations
    },
    front$sessions
  )
  if (length(sessions) == 0) {
    return(
      http_response(
        404L
      )
    )
  }
  for (session in sessions) {
    session$elicitations <- setdiff(
      session$elicitations,
      id
    )
    session$notify(
      list(
        jsonrpc = "2.0",
        method = "notifications/elicitation/complete",
        params = list(
          elicitationId = id
        )
      )
    )
  }
  http_response(
    200L
  )
}
