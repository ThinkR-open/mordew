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
#' error saying so. Each call gets an ID of its own, `page-` followed by 16
#' random hexadecimal characters, which the package adds to the query of
#' the URL as `elicitationId`: the page reads it there. Over HTTP, once the
#' user is done, the server of the page can send `{"elicitationId": id}` in
#' a POST to `/elicitation/complete` on the MCP server, with its token if
#' it has one: the client that got `id`, and no other, is then told with
#' `notifications/elicitation/complete`, and can call again by itself.
#' A 2026-07-28 client gets instead a result that asks for the page, under
#' `id`, and calls again once the user is done or declined: the function
#' runs again, and calls `elicit_url()` again, under a new ID, as long as
#' the page has not received what it needs.
#'
#' @param url The `http` or `https` URL of the page, without credentials or
#'   personal data in it. Use `https` outside development. The server only
#'   checks its scheme, the credentials and control characters: it cannot
#'   tell a token in the query, which must not be there either.
#' @param message A sentence telling the user why the page must be opened.
#'
#' @return Does not return: it signals an error.
#' @examples
#' # In a tool: the call stops, and the client offers the page to the user.
#' connect_account <- function() {
#'   elicit_url(
#'     "https://runlog.example/connect",
#'     "Connect your running account."
#'   )
#' }
#' @export
elicit_url <- function(
  url,
  message
) {
  if (
    !is_string(url) ||
      !grepl("^https?://[^[:space:][:cntrl:]]+$", url, ignore.case = TRUE)
  ) {
    stop(
      "`url` must be an http or https URL.",
      call. = FALSE
    )
  }
  if (grepl("^https?://[^/?#]*@", url, ignore.case = TRUE)) {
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
  id <- page_id()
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
          url = page_url(
            url,
            id
          ),
          message = sanitize_text(
            message
          )
        )
      )
    )
  )
}

page_id <- function() {
  replica <- Sys.getenv(
    "MORDEW_REPLICA"
  )
  paste(
    c(
      if (nzchar(replica)) replica,
      paste0(
        "page-",
        nanonext::random(
          8
        )
      )
    ),
    collapse = "."
  )
}

page_url <- function(
  url,
  id
) {
  sub(
    "^([^#]*)",
    paste0(
      "\\1",
      if (grepl("^[^#]*[?]", url)) "&" else "?",
      "elicitationId=",
      id
    ),
    url
  )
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
  if (!identical(message[["method"]], "tools/call")) {
    return(
      NULL
    )
  }
  entry <- entry_of(
    front$registry,
    params[["name"]]
  )
  arguments <- present_arguments(
    params,
    entry$tool$inputSchema
  )
  valid <- !is.null(entry$elicit) &&
    is_named_call(
      params
    ) &&
    is.null(
      validate_arguments(
        arguments,
        entry$tool$inputSchema
      )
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
  list(
    method = "elicitation/create",
    params = list(
      mode = "form",
      message = message,
      requestedSchema = schema
    ),
    refusal = "asks the user before it runs, and the client cannot ask.",
    outcome = function(answer) {
      answer_outcome(
        answer,
        schema
      )
    }
  )
}

sample_question <- function(
  message,
  schema
) {
  c(
    unclass(
      input_sample(
        message
      )
    ),
    list(
      refusal = "asks the model of the client before it runs, and the client cannot sample.",
      outcome = function(answer) {
        sample_outcome(
          answer,
          schema
        )
      }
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
  if (identical(answer$result$stopReason, "maxTokens")) {
    return(
      "The model of the client reached its token limit: its text is cut."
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
  problem <- validate_arguments(
    content,
    schema,
    "field"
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
            vapply(
              as.list(
                value
              ),
              format,
              "",
              scientific = FALSE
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

ask_client <- function(
  front,
  call,
  requests
) {
  ids <- paste0(
    "mordew-",
    replicate(
      length(
        requests
      ),
      nanonext::random(
        8
      )
    )
  )
  answered <- Map(
    function(id, request) {
      answer <- promises::promise(
        function(resolve, reject) {
          front$elicitations[[id]] <- list(
            scope = call$scope,
            resolve = resolve,
            call = call
          )
        }
      )
      call$send(
        list(
          jsonrpc = "2.0",
          id = id,
          method = request$method,
          params = request$params
        )
      )
      answer
    },
    ids,
    requests
  )
  call$open()
  call$cancel <- function() {
    call$close()
    waiting <- front$elicitations[intersect(ids, names(front$elicitations))]
    front$elicitations[names(waiting)] <- NULL
    for (id in names(waiting)) {
      call$send(
        list(
          jsonrpc = "2.0",
          method = "notifications/cancelled",
          params = list(
            requestId = id,
            reason = "The call was cancelled."
          )
        )
      )
      waiting[[id]]$resolve(
        NULL
      )
    }
  }
  promises::then(
    promises::promise_all(
      .list = unname(
        answered
      )
    ),
    function(answers) {
      call$close()
      if (!call$cancelled) {
        stats::setNames(
          answers,
          names(requests)
        )
      }
    }
  )
}

ask_user <- function(
  front,
  call,
  question,
  message,
  then
) {
  if (
    !input_supported(
      question,
      call$client
    )
  ) {
    return(
      failure_response(
        message,
        paste0(
          "The tool `",
          question$tool,
          "` ",
          question$refusal
        )
      )
    )
  }
  promises::then(
    ask_client(
      front,
      call,
      list(
        question
      )
    ),
    function(answers) {
      if (!is.null(answers)) {
        follow_answer(
          answers[[1]],
          question,
          message,
          call,
          then
        )
      }
    }
  )
}

ask_in_result <- function(
  call,
  question,
  message,
  then
) {
  answer <- call$answers[["mordew-question"]]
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
  needs <- unmet_needs(
    list(
      question
    ),
    call$client
  )
  rpc_response(
    message[["id"]],
    if (!is.null(needs)) {
      missing_capability(
        needs$need,
        needs$required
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
    return(
      failure_response(
        message,
        outcome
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
  problem <- content_problem(
    answer$result$content,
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
    content = as.list(
      answer$result$content
    )
  )
}

is_answer <- function(
  message
) {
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
