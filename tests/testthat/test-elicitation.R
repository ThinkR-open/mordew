note_registry <- list(
  note_run = list(
    fun = "note_run",
    tool = list(
      name = "note_run",
      inputSchema = type_object(
        run_id = type_integer()
      )$schema,
      execution = list(
        taskSupport = "optional"
      )
    ),
    returns = "text",
    elicit = list(
      message = "Add a note to run {run_id}?",
      requestedSchema = type_object(
        note = type_string(
          max_length = 10
        )
      )$schema
    )
  )
)

note_body <- function(
  arguments = list(
    run_id = 12
  ),
  task = NULL
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = Filter(
          Negate(
            is.null
          ),
          list(
            name = "note_run",
            arguments = arguments,
            task = task
          )
        )
      )
    )
  )
}

local_note_front <- function(
  answer = function(call) {
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = paste(
              "Noted:",
              call$elicited$note
            )
          )
        )
      )
    )
  },
  registry = note_registry,
  env = parent.frame()
) {
  local_mocked_bindings(
    in_worker = function(
      message,
      package,
      server,
      timeout,
      call
    ) {
      promises::promise_resolve(
        answer(
          call
        )
      )
    },
    .env = env
  )
  new_front(
    registry = registry,
    pool = new_pool(
      "runlog",
      1,
      60,
      0
    )
  )
}

test_that("a tool that asks the user sends elicitation/create, then runs with the answer", {
  front <- local_note_front()
  peer <- asking_peer()

  response <- front_respond(
    note_body(),
    front,
    peer
  )
  question <- peer$sent[[1]]

  expect_match(
    question$id,
    "^mordew-[0-9a-f]{16}$"
  )
  expect_identical(
    question[c(
      "jsonrpc",
      "method"
    )],
    list(
      jsonrpc = "2.0",
      method = "elicitation/create"
    )
  )
  expect_identical(
    question$params,
    list(
      mode = "form",
      message = "Add a note to run 12?",
      requestedSchema = note_registry$note_run$elicit$requestedSchema
    )
  )
  expect_null(
    front_respond(
      answer_body(
        question$id,
        list(
          action = "accept",
          content = list(
            note = "Tired."
          )
        )
      ),
      front,
      peer
    )
  )
  expect_identical(
    result_text(
      settle(
        response
      )
    ),
    "Noted: Tired."
  )
})

test_that("a tool that asks the user does not run unless the user accepts with a fitting answer", {
  outcome <- function(answer) {
    front <- local_note_front()
    peer <- asking_peer()
    response <- front_respond(
      note_body(),
      front,
      peer
    )
    front_respond(
      do.call(
        answer_body,
        c(
          list(
            peer$sent[[1]]$id
          ),
          answer
        )
      ),
      front,
      peer
    )
    response <- settle(
      response
    )
    c(
      result_text(
        response
      ),
      response$result$isError
    )
  }

  expect_identical(
    list(
      outcome(
        list(
          result = list(
            action = "decline"
          )
        )
      ),
      outcome(
        list(
          result = list(
            action = "cancel"
          )
        )
      ),
      outcome(
        list(
          error = list(
            code = -32602,
            message = "No form here."
          )
        )
      ),
      outcome(
        list(
          result = list(
            action = "accept",
            content = list(
              note = "Far too long a note."
            )
          )
        )
      ),
      outcome(
        list(
          result = list(
            action = "accept",
            content = 42
          )
        )
      ),
      outcome(
        list(
          result = list(
            action = "accept",
            content = "pwned"
          )
        )
      ),
      outcome(
        list(
          result = list(
            action = "accept",
            content = list(
              1,
              2,
              3
            )
          )
        )
      )
    ),
    list(
      c(
        "The user declined to run the tool.",
        "TRUE"
      ),
      c(
        "The user dismissed the question, so the tool did not run.",
        "TRUE"
      ),
      c(
        "The client could not ask the user: No form here.",
        "TRUE"
      ),
      c(
        "The answer of the user does not fit the form: Field `note` must be at most 10 characters long.",
        "TRUE"
      ),
      c(
        "The answer of the user does not fit the form: Its content is not an object.",
        "TRUE"
      ),
      c(
        "The answer of the user does not fit the form: Its content is not an object.",
        "TRUE"
      ),
      c(
        "The answer of the user does not fit the form: Its content is not an object.",
        "TRUE"
      )
    )
  )
})

test_that("a tool that asks the user does not run for a client that cannot ask", {
  front <- local_note_front()

  for (client in list(
    NULL,
    empty_object(),
    list(elicitation = list(url = empty_object()))
  )) {
    expect_identical(
      result_text(
        front_respond(
          note_body(),
          front,
          asking_peer(
            client = client
          )
        )
      ),
      "The tool `note_run` asks the user before it runs, and the client cannot ask."
    )
  }
})

test_that("a tool call with arguments the schema rejects goes to the worker without a question", {
  front <- local_note_front(
    function(call) {
      list(
        jsonrpc = "2.0",
        id = 1,
        result = list(
          content = list(
            list(
              type = "text",
              text = "Rejected by the worker."
            )
          )
        )
      )
    }
  )
  peer <- asking_peer()

  expect_identical(
    result_text(
      settle(
        front_respond(
          note_body(
            list(
              run_id = "twelve"
            )
          ),
          front,
          peer
        )
      )
    ),
    "Rejected by the worker."
  )
  expect_length(
    peer$sent,
    0
  )
})

test_that("only the client that was asked can answer", {
  front <- local_note_front()
  peer <- asking_peer()
  response <- front_respond(
    note_body(),
    front,
    peer
  )
  accept <- answer_body(
    peer$sent[[1]]$id,
    list(
      action = "accept",
      content = list(
        note = "Tired."
      )
    )
  )

  front_respond(
    accept,
    front,
    asking_peer(
      "s2"
    )
  )
  front_respond(
    answer_body(
      "mordew-unknown",
      list(
        action = "decline"
      )
    ),
    front,
    peer
  )
  pending <- length(
    front$elicitations
  )
  front_respond(
    accept,
    front,
    peer
  )

  expect_identical(
    pending,
    1L
  )
  expect_identical(
    result_text(
      settle(
        response
      )
    ),
    "Noted: Tired."
  )
})

test_that("cancelling a call that waits for the user cancels its question", {
  front <- local_note_front()
  peer <- asking_peer()
  response <- front_respond(
    note_body(),
    front,
    peer
  )
  id <- peer$sent[[1]]$id

  suppressMessages(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}',
      front,
      peer
    )
  )

  expect_null(
    settle(
      response
    )
  )
  expect_identical(
    peer$sent[[2]],
    list(
      jsonrpc = "2.0",
      method = "notifications/cancelled",
      params = list(
        requestId = id,
        reason = "The call was cancelled."
      )
    )
  )
  expect_length(
    front$elicitations,
    0
  )
  expect_length(
    front$calls,
    0
  )
})

test_that("a tool that asks the user runs as a task with the answer", {
  front <- local_note_front()
  elicited <- NULL
  front$tasks <- new_task_store(
    start = function(message, call) {
      elicited <<- call$elicited
      list(
        data = NULL
      )
    },
    wait = function(handle, then) {
      then()
    }
  )
  peer <- asking_peer()
  response <- front_respond(
    note_body(
      task = empty_object()
    ),
    front,
    peer
  )
  front_respond(
    answer_body(
      peer$sent[[1]]$id,
      list(
        action = "accept",
        content = list(
          note = "Tired."
        )
      )
    ),
    front,
    peer
  )

  expect_identical(
    settle(
      response
    )$result$task$status,
    "working"
  )
  expect_identical(
    elicited,
    list(
      note = "Tired."
    )
  )
})

test_that("a call that needs a web page tells a client that cannot open one", {
  required <- function(call) {
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32042,
        message = "This request requires more information."
      )
    )
  }
  front <- local_note_front(
    required
  )
  front$registry$note_run$elicit <- NULL
  answer <- function(client) {
    settle(
      front_respond(
        note_body(),
        front,
        asking_peer(
          client = client
        )
      )
    )
  }

  expect_identical(
    answer(
      list(
        elicitation = empty_object()
      )
    )$result$content[[1]]$text,
    "This request needs the user to open a web page, and the client cannot open one."
  )
  expect_identical(
    answer(
      list(
        elicitation = list(
          url = empty_object()
        )
      )
    )$error$code,
    -32042
  )
})

test_that("fill_arguments() puts the arguments of the model in the question", {
  expect_identical(
    fill_arguments(
      "Note runs {run_ids} on {surface}{missing} at {pace}?\033[31m",
      list(
        run_ids = list(
          12,
          13
        ),
        surface = "road\033[31m",
        pace = list(
          min = 5,
          max = 6
        )
      )
    ),
    'Note runs 12, 13 on road at {"min":5,"max":6}?'
  )
})

test_that("fill_arguments() writes numbers without scientific notation", {
  expect_identical(
    fill_arguments(
      "Delete runs {run_ids} of {km} km?",
      list(
        run_ids = list(
          12,
          100000
        ),
        km = 0.5
      )
    ),
    "Delete runs 12, 100000 of 0.5 km?"
  )
})

test_that("fill_arguments() leaves the braces of an argument as they are", {
  expect_identical(
    fill_arguments(
      "Rename {old} to {new}?",
      list(
        old = "{new}",
        new = "tempo"
      )
    ),
    "Rename {new} to tempo?"
  )
})

test_that("handle_http() accepts the answer of the client with 202", {
  expect_identical(
    handle_http(
      http_request(
        answer_body(
          "mordew-unknown",
          list(
            action = "decline"
          )
        )
      )
    )$status,
    202L
  )
})

url_required_answer <- function(call) {
  list(
    jsonrpc = "2.0",
    id = 1,
    error = list(
      code = -32042,
      message = "This request requires more information.",
      data = list(
        elicitations = list(
          list(
            mode = "url",
            elicitationId = "e1",
            url = "https://example.com/connect",
            message = "Connect your watch."
          )
        )
      )
    )
  )
}

test_that("a call that needs a web page keeps its elicitation ID for the session that got it", {
  front <- local_note_front(
    url_required_answer
  )
  front$registry$note_run$elicit <- NULL
  kept <- function(client) {
    peer <- asking_peer(
      client = client
    )
    settle(
      front_respond(
        note_body(),
        front,
        peer
      )
    )
    peer$session$elicitations
  }

  expect_identical(
    kept(
      list(
        elicitation = list(
          url = empty_object()
        )
      )
    ),
    "e1"
  )
  expect_null(
    kept(
      list(
        elicitation = empty_object()
      )
    )
  )
})

complete_request <- function(
  body,
  method = "POST"
) {
  http_request(
    body,
    method = method,
    path = "/elicitation/complete"
  )
}

test_that("handle_http() tells the session that got an elicitation ID that the user is done, once", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    )
  )
  id <- start_session(
    front
  )
  session <- front$sessions[[id]]
  session$elicitations <- "e1"
  notified <- list()
  session$notify <- function(message) {
    notified[[length(notified) + 1]] <<- message
  }

  done <- handle_http(
    complete_request(
      '{"elicitationId":"e1"}'
    ),
    front
  )
  again <- handle_http(
    complete_request(
      '{"elicitationId":"e1"}'
    ),
    front
  )

  expect_identical(
    c(
      done$status,
      again$status
    ),
    c(
      200L,
      404L
    )
  )
  expect_identical(
    notified,
    list(
      list(
        jsonrpc = "2.0",
        method = "notifications/elicitation/complete",
        params = list(
          elicitationId = "e1"
        )
      )
    )
  )
  expect_length(
    session$elicitations,
    0
  )
})

test_that("handle_http() tells only the session that called when two sessions ask for the same web page", {
  front <- url_front()
  notified <- character()
  sessions <- lapply(
    c(
      "s1",
      "s2"
    ),
    function(name) {
      id <- start_session(
        front
      )
      session <- front$sessions[[id]]
      session$notify <- function(message) {
        notified <<- c(
          notified,
          name
        )
      }
      settle(
        front_respond(
          '{"jsonrpc":"2.0","id":1,"method":"resources/read","params":{"uri":"runlog://key"}}',
          front,
          new_peer(
            name,
            list(
              elicitation = list(
                url = empty_object()
              )
            ),
            session = session
          )
        )
      )
      session
    }
  )

  handle_http(
    complete_request(
      paste0(
        '{"elicitationId":"',
        sessions[[1]]$elicitations,
        '"}'
      )
    ),
    front
  )

  expect_identical(
    notified,
    "s1"
  )
})

test_that("handle_http() answers a completion without an elicitation ID with 400, another method with 405, and no token with 401", {
  expect_identical(
    vapply(
      list(
        '{"elicitationId":12}',
        "not json",
        '"e1"'
      ),
      function(body) {
        handle_http(
          complete_request(
            body
          )
        )$status
      },
      integer(1)
    ),
    c(
      400L,
      400L,
      400L
    )
  )
  expect_identical(
    handle_http(
      complete_request(
        "",
        "GET"
      )
    ),
    list(
      status = 405L,
      headers = list(
        Allow = "POST"
      ),
      body = ""
    )
  )
  expect_identical(
    handle_http(
      complete_request(
        '{"elicitationId":"e1"}'
      ),
      token = "s3cret"
    )$status,
    401L
  )
})

modern_note_body <- function(
  responses = NULL,
  capabilities = list(
    elicitation = empty_object()
  )
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = Filter(
          Negate(
            is.null
          ),
          list(
            name = "note_run",
            arguments = list(
              run_id = 12
            ),
            inputResponses = responses,
            `_meta` = list(
              "io.modelcontextprotocol/protocolVersion" = "2026-07-28",
              "io.modelcontextprotocol/clientCapabilities" = capabilities
            )
          )
        )
      )
    )
  )
}

test_that("a 2026-07-28 tool that asks the user answers input_required with the question, then runs with the answer of the retry", {
  front <- local_note_front()
  peer <- asking_peer()

  expect_identical(
    front_respond(
      modern_note_body(),
      front,
      peer
    )$result[c(
      "resultType",
      "inputRequests"
    )],
    list(
      resultType = "input_required",
      inputRequests = list(
        "mordew-question" = list(
          method = "elicitation/create",
          params = list(
            mode = "form",
            message = "Add a note to run 12?",
            requestedSchema = note_registry$note_run$elicit$requestedSchema
          )
        )
      )
    )
  )
  expect_length(
    peer$sent,
    0
  )
  expect_identical(
    result_text(
      settle(
        front_respond(
          modern_note_body(
            list(
              "mordew-question" = list(
                action = "accept",
                content = list(
                  note = "Tired."
                )
              )
            )
          ),
          front,
          peer
        )
      )
    ),
    "Noted: Tired."
  )
})

test_that("a 2026-07-28 tool reads the confirmation that the requestState carries, and does not ask it again", {
  front <- local_note_front()
  message <- json_message(
    modern_note_body()
  )
  message$params$requestState <- seal_inputs(
    list(
      result = list(
        resultType = "input_required",
        inputRequests = list(
          year = list(
            method = "elicitation/create",
            params = empty_object()
          )
        )
      )
    ),
    front,
    message,
    list(
      "mordew-question" = list(
        action = "accept",
        content = list(
          note = "Tired."
        )
      )
    ),
    message$params[["_meta"]][["io.modelcontextprotocol/clientCapabilities"]]
  )$result$requestState

  expect_identical(
    result_text(
      settle(
        front_respond(
          as.character(
            json_line(
              message
            )
          ),
          front,
          asking_peer()
        )
      )
    ),
    "Noted: Tired."
  )
})

test_that("a 2026-07-28 tool that asks the user does not run unless the retry accepts with a fitting answer", {
  front <- local_note_front()
  outcome <- function(answer) {
    response <- front_respond(
      modern_note_body(
        list(
          "mordew-question" = answer
        )
      ),
      front,
      asking_peer()
    )
    c(
      result_text(
        response
      ),
      response$result$isError
    )
  }

  expect_identical(
    list(
      outcome(
        list(
          action = "decline"
        )
      ),
      outcome(
        list(
          action = "accept",
          content = list(
            note = "Far too long a note."
          )
        )
      )
    ),
    list(
      c(
        "The user declined to run the tool.",
        "TRUE"
      ),
      c(
        "The answer of the user does not fit the form: Field `note` must be at most 10 characters long.",
        "TRUE"
      )
    )
  )
})

test_that("a 2026-07-28 tool that asks the user answers -32021 to a client that cannot ask in a form", {
  front <- local_note_front()

  for (capabilities in list(
    empty_object(),
    list(
      elicitation = list(
        url = empty_object()
      )
    )
  )) {
    expect_identical(
      front_respond(
        modern_note_body(
          capabilities = capabilities
        ),
        front,
        asking_peer()
      )$error,
      list(
        code = -32021,
        message = "This request needs the form mode of elicitation, which the client did not declare.",
        data = list(
          requiredCapabilities = list(
            elicitation = list(
              form = empty_object()
            )
          )
        )
      )
    )
  }
})

test_that("a 2026-07-28 tool call that needs a web page gets -32021, not the 2025-11-25 fallback, from a client that cannot open one", {
  front <- local_note_front(
    function(call) {
      list(
        jsonrpc = "2.0",
        id = 1,
        error = list(
          code = -32042,
          message = "This request requires more information.",
          data = list(
            elicitations = list(
              list(
                mode = "url",
                elicitationId = "runlog-key",
                url = "https://runlog.example/key",
                message = "Give runlog your API key."
              )
            )
          )
        )
      )
    }
  )
  front$registry$note_run$elicit <- NULL

  expect_identical(
    settle(
      front_respond(
        modern_note_body(),
        front,
        asking_peer()
      )
    )$error$code,
    -32021
  )
})

sample_registry <- note_registry
sample_registry$note_run$elicit <- list(
  message = "Write a note on run {run_id}.",
  requestedSchema = type_object(
    note = type_string()
  )$schema,
  method = "sampling/createMessage"
)

sample_request <- list(
  messages = list(
    list(
      role = "user",
      content = list(
        type = "text",
        text = "Write a note on run 12."
      )
    )
  ),
  maxTokens = 1000
)

model_answer <- function(
  content = list(
    type = "text",
    text = "Tired."
  )
) {
  list(
    role = "assistant",
    content = content,
    model = "runlog-model",
    stopReason = "endTurn"
  )
}

test_that("a tool that asks the model sends sampling/createMessage, then runs with its text", {
  front <- local_note_front(
    registry = sample_registry
  )
  peer <- asking_peer(
    client = list(
      sampling = empty_object()
    )
  )

  response <- front_respond(
    note_body(),
    front,
    peer
  )
  question <- peer$sent[[1]]

  expect_identical(
    question[c(
      "method",
      "params"
    )],
    list(
      method = "sampling/createMessage",
      params = sample_request
    )
  )
  front_respond(
    answer_body(
      question$id,
      model_answer()
    ),
    front,
    peer
  )
  expect_identical(
    result_text(
      settle(
        response
      )
    ),
    "Noted: Tired."
  )
})

test_that("a tool that asks the model does not run without a text from the model", {
  outcome <- function(answer) {
    front <- local_note_front(
      registry = sample_registry
    )
    peer <- asking_peer(
      client = list(
        sampling = empty_object()
      )
    )
    response <- front_respond(
      note_body(),
      front,
      peer
    )
    front_respond(
      do.call(
        answer_body,
        c(
          list(
            peer$sent[[1]]$id
          ),
          answer
        )
      ),
      front,
      peer
    )
    response <- settle(
      response
    )
    c(
      result_text(
        response
      ),
      response$result$isError
    )
  }

  expect_identical(
    list(
      outcome(
        list(
          error = list(
            code = -1,
            message = "The user rejected the request."
          )
        )
      ),
      outcome(
        list(
          result = model_answer(
            list(
              type = "image",
              data = "",
              mimeType = "image/png"
            )
          )
        )
      ),
      outcome(
        list(
          result = model_answer(
            list(
              list(
                type = "text",
                text = "Tired"
              ),
              list(
                type = "text",
                text = "legs."
              )
            )
          )
        )
      )
    ),
    list(
      c(
        "The client could not ask the model: The user rejected the request.",
        "TRUE"
      ),
      c(
        "The model of the client answered without text.",
        "TRUE"
      ),
      "Noted: Tired\nlegs."
    )
  )
})

test_that("a tool that asks the model does not run for a client that cannot sample", {
  expect_identical(
    result_text(
      front_respond(
        note_body(),
        local_note_front(
          registry = sample_registry
        ),
        asking_peer()
      )
    ),
    "The tool `note_run` asks the model of the client before it runs, and the client cannot sample."
  )
})

test_that("a 2026-07-28 tool that asks the model answers input_required with the request, then runs with the text of the retry", {
  front <- local_note_front(
    registry = sample_registry
  )
  sampling <- list(
    sampling = empty_object()
  )

  expect_identical(
    front_respond(
      modern_note_body(
        capabilities = sampling
      ),
      front,
      asking_peer()
    )$result$inputRequests,
    list(
      "mordew-question" = list(
        method = "sampling/createMessage",
        params = sample_request
      )
    )
  )
  expect_identical(
    result_text(
      settle(
        front_respond(
          modern_note_body(
            list(
              "mordew-question" = model_answer()
            ),
            sampling
          ),
          front,
          asking_peer()
        )
      )
    ),
    "Noted: Tired."
  )
  expect_identical(
    front_respond(
      modern_note_body(),
      front,
      asking_peer()
    )$error,
    list(
      code = -32021,
      message = "This request needs sampling, which the client did not declare.",
      data = list(
        requiredCapabilities = list(
          sampling = empty_object()
        )
      )
    )
  )
})

test_that("the text of the model for @mcpSample is checked against the type of its parameter", {
  outcome <- sample_question(
    "Write a note.",
    type_object(
      note = type_string(
        max_length = 5
      )
    )$schema
  )$outcome

  expect_identical(
    outcome(
      list(
        result = list(
          content = list(
            type = "text",
            text = "Tired"
          )
        )
      )
    ),
    list(
      content = list(
        note = "Tired"
      )
    )
  )
  expect_match(
    outcome(
      list(
        result = list(
          content = list(
            type = "text",
            text = "Much too long"
          )
        )
      )
    ),
    "^The text of the model does not fit `note`: Field `note` must "
  )
  expect_identical(
    outcome(
      list(
        result = list(
          content = list(
            type = "text",
            text = "Tir"
          ),
          stopReason = "maxTokens"
        )
      )
    ),
    "The model of the client reached its token limit: its text is cut."
  )
})
