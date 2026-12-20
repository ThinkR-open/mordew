name_form <- function() {
  input_form(
    "What is your name?",
    name = type_string()
  )
}

local_inputs <- function(
  answers = list(),
  client = empty_object(),
  env = parent.frame()
) {
  the$inputs <- list(
    answers = answers,
    client = client
  )
  withr::defer(
    the$inputs <- NULL,
    envir = env
  )
}

test_that("input_form(), input_sample() and input_roots() build the requests of ask()", {
  expect_identical(
    unclass(
      name_form()
    ),
    list(
      method = "elicitation/create",
      params = list(
        mode = "form",
        message = "What is your name?",
        requestedSchema = list(
          type = "object",
          properties = list(
            name = list(
              type = "string"
            )
          ),
          required = list(
            "name"
          )
        )
      )
    )
  )
  expect_identical(
    unclass(
      input_sample(
        "Generate a greeting",
        max_tokens = 50
      )
    ),
    list(
      method = "sampling/createMessage",
      params = list(
        messages = list(
          list(
            role = "user",
            content = list(
              type = "text",
              text = "Generate a greeting"
            )
          )
        ),
        maxTokens = 50
      )
    )
  )
  expect_identical(
    unclass(
      input_roots()
    ),
    list(
      method = "roots/list",
      params = empty_object()
    )
  )
})

test_that("input_form() without fields asks with an empty form", {
  expect_identical(
    as.character(
      json_line(
        input_form(
          "Remove every run?"
        )$params$requestedSchema
      )
    ),
    '{"type":"object","properties":{},"required":[]}'
  )
})

test_that("input_form() refuses a field without a name", {
  expect_error(
    input_form(
      "What is your name?",
      type_string()
    ),
    "Every field of `input_form()` needs a name.",
    fixed = TRUE
  )
})

test_that("input_form() takes the types of an MCP form only", {
  for (field in list(
    type_object(
      street = type_string()
    ),
    type_array(
      type_string()
    )
  )) {
    expect_error(
      input_form(
        "Where do you run?",
        place = field
      ),
      "`place` is not a string, a number, an integer, a boolean or choices, the only types MCP forms take.",
      fixed = TRUE
    )
  }
  expect_no_error(
    input_form(
      "Where do you run?",
      surface = type_enum(
        c(
          "road",
          "trail"
        )
      ),
      surfaces = type_array(
        type_enum(
          c(
            "road",
            "trail"
          )
        )
      ),
      laps = type_integer(),
      indoors = type_boolean()
    )
  )
})

test_that("ask() returns the answers of the client, by name", {
  local_inputs(
    list(
      user_name = list(
        action = "accept",
        content = list(
          name = "Ada"
        )
      ),
      other = list()
    )
  )

  expect_identical(
    ask(
      user_name = name_form()
    ),
    list(
      user_name = list(
        action = "accept",
        content = list(
          name = "Ada"
        )
      )
    )
  )
})

test_that("ask() stops on a key that names another request earlier in the call", {
  local_inputs(
    list(
      q = list(
        action = "accept",
        content = list(
          name = "Ada"
        )
      )
    )
  )

  ask(
    q = name_form()
  )
  expect_identical(
    ask(
      q = name_form()
    )$q$content$name,
    "Ada"
  )
  expect_error(
    ask(
      q = input_form(
        "How old are you?",
        age = type_integer()
      )
    ),
    "`ask()` got the key `q` for two requests: give each request its own key.",
    fixed = TRUE
  )
})

test_that("ask() outside a call keeps no request, and asks for each one", {
  for (field in list(
    list(
      name = type_string()
    ),
    list(
      age = type_integer()
    )
  )) {
    expect_s3_class(
      tryCatch(
        ask(
          q = do.call(
            input_form,
            c(
              list(
                "About you?"
              ),
              field
            )
          )
        ),
        mordew_input_required = identity
      ),
      "mordew_input_required"
    )
  }
  expect_null(
    the$inputs
  )
})

test_that("ask() stops on an accepted form whose content does not fit the form", {
  local_inputs(
    list(
      user_name = list(
        action = "accept",
        content = list(
          name = 5
        )
      )
    )
  )

  expect_error(
    ask(
      user_name = name_form()
    ),
    "The answer to `user_name` does not fit its form: Field `name` must be of type string.",
    fixed = TRUE
  )
})

test_that("ask() stops on an accepted form whose content is not an object", {
  local_inputs(
    list(
      note = list(
        action = "accept",
        content = "abc"
      )
    )
  )

  expect_error(
    ask(
      note = input_form(
        "Any note on the run?",
        note = type_string(
          required = FALSE
        )
      )
    ),
    "The answer to `note` does not fit its form: Its content is not an object.",
    fixed = TRUE
  )
})

test_that("ask() stops on the answer to a form that is not accept, decline or cancel", {
  for (answer in list(
    list(
      content = list(
        name = "Ada"
      )
    ),
    list(
      action = "maybe"
    ),
    "accept"
  )) {
    local_inputs(
      list(
        user_name = answer
      )
    )

    expect_error(
      ask(
        user_name = name_form()
      ),
      "The answer to `user_name` is not `accept`, `decline` or `cancel`.",
      fixed = TRUE
    )
  }
})

test_that("ask() returns a form the user declined without checking its content", {
  local_inputs(
    list(
      user_name = list(
        action = "decline"
      )
    )
  )

  expect_identical(
    ask(
      user_name = name_form()
    ),
    list(
      user_name = list(
        action = "decline"
      )
    )
  )
})

test_that("ask() returns the answers to input_sample() and input_roots() as they come", {
  answers <- list(
    greeting = list(
      role = "assistant",
      content = list(
        type = "text",
        text = "Hello"
      ),
      model = "runner"
    ),
    folders = list(
      roots = list()
    )
  )
  local_inputs(
    answers
  )

  expect_identical(
    ask(
      greeting = input_sample(
        "Generate a greeting",
        max_tokens = 50
      ),
      folders = input_roots()
    ),
    answers
  )
})

test_that("ask() stops the call with the requests the client has not answered", {
  local_inputs(
    list(
      user_name = list(
        action = "accept"
      )
    )
  )

  stopped <- tryCatch(
    ask(
      user_name = name_form(),
      greeting = input_sample(
        "Generate a greeting"
      )
    ),
    mordew_input_required = identity
  )

  expect_identical(
    stopped$requests,
    list(
      greeting = input_sample(
        "Generate a greeting"
      )
    )
  )
  expect_identical(
    conditionMessage(
      stopped
    ),
    "The call needs the answers of the client to: greeting."
  )
})

test_that("ask() takes named requests only", {
  for (requests in list(
    list(),
    list(
      input_roots()
    ),
    list(
      roots = "roots/list"
    )
  )) {
    expect_error(
      do.call(
        ask,
        requests
      ),
      "`ask()` takes named requests made by `input_form()`, `input_sample()` or `input_roots()`.",
      fixed = TRUE
    )
  }
})

test_that("can_ask() tells whether the client declared what a request needs", {
  local_inputs(
    client = list(
      sampling = empty_object()
    )
  )

  expect_identical(
    c(
      can_ask(
        input_sample(
          "Generate a greeting"
        )
      ),
      can_ask(
        name_form()
      ),
      can_ask(
        input_roots()
      )
    ),
    c(
      TRUE,
      FALSE,
      FALSE
    )
  )
})

local_ask_front <- function(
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
      local_inputs(
        call$answers,
        call$client
      )
      promises::promise_resolve(
        c(
          list(
            jsonrpc = "2.0",
            id = 1
          ),
          tryCatch(
            {
              first <- ask(
                step1 = name_form()
              )
              second <- ask(
                step2 = input_form(
                  "Favourite colour?",
                  color = type_string()
                )
              )
              list(
                result = list(
                  content = list(
                    list(
                      type = "text",
                      text = paste(
                        first$step1$content$name,
                        second$step2$content$color
                      )
                    )
                  )
                )
              )
            },
            mordew_input_required = input_needed
          )
        )
      )
    },
    .env = env
  )
  new_front(
    registry = list(
      pick = list(
        fun = "pick",
        tool = list(
          name = "pick",
          inputSchema = type_object()$schema
        ),
        returns = "text"
      )
    ),
    pool = new_pool(
      "runlog",
      1,
      60,
      0
    )
  )
}

pick_body <- function(
  responses = NULL,
  state = NULL,
  name = "pick",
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
            name = name,
            arguments = empty_object(),
            inputResponses = responses,
            requestState = state,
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

accepted <- function(
  ...
) {
  list(
    action = "accept",
    content = list(
      ...
    )
  )
}

test_that("a 2026-07-28 call that asks the client goes round by round, with the answers so far in a signed requestState", {
  front <- local_ask_front()
  ask_round <- function(...) {
    settle(
      front_respond(
        pick_body(
          ...
        ),
        front,
        asking_peer()
      )
    )$result
  }

  first <- ask_round()
  second <- ask_round(
    list(
      step1 = accepted(
        name = "Ada"
      )
    ),
    first$requestState
  )

  expect_identical(
    list(
      names(
        first$inputRequests
      ),
      names(
        second$inputRequests
      )
    ),
    list(
      "step1",
      "step2"
    )
  )
  expect_match(
    first$requestState,
    "^[A-Za-z0-9+/=]+[.][0-9a-f]{64}$"
  )
  expect_identical(
    ask_round(
      list(
        step2 = accepted(
          color = "teal"
        )
      ),
      second$requestState
    )$content[[1]]$text,
    "Ada teal"
  )
})

test_that("a 2026-07-28 requestState is on one line, however long the answers", {
  front <- local_ask_front()
  ask_round <- function(...) {
    settle(
      front_respond(
        pick_body(
          ...
        ),
        front,
        asking_peer()
      )
    )$result
  }

  first <- ask_round()
  second <- ask_round(
    list(
      step1 = accepted(
        name = strrep(
          "A",
          100
        )
      )
    ),
    first$requestState
  )

  expect_match(
    second$requestState,
    "^[A-Za-z0-9+/=]+[.][0-9a-f]{64}$"
  )
})

test_that("a 2026-07-28 call refuses a requestState the server did not give for it", {
  front <- local_ask_front()
  state <- settle(
    front_respond(
      pick_body(),
      front,
      asking_peer()
    )
  )$result$requestState
  refused <- list(
    code = -32602,
    message = "The requestState of the request is not one the server gave for this call, or it has expired."
  )

  expect_identical(
    list(
      front_respond(
        pick_body(
          state = paste0(
            "e30=",
            sub(
              "^[^.]*",
              "",
              state
            )
          )
        ),
        front,
        asking_peer()
      )$error,
      front_respond(
        pick_body(
          state = state,
          name = "other"
        ),
        front,
        asking_peer()
      )$error
    ),
    list(
      refused,
      refused
    )
  )
})

test_that("a 2026-07-28 requestState is tied to the arguments of its call, in any order, and expires", {
  front <- local_ask_front()
  with_arguments <- function(
    arguments,
    state = NULL
  ) {
    front_respond(
      sub(
        '"arguments":{}',
        paste0(
          '"arguments":',
          arguments
        ),
        pick_body(
          state = state
        ),
        fixed = TRUE
      ),
      front,
      asking_peer()
    )
  }
  state <- settle(
    with_arguments(
      '{"year":2025,"kind":{"b":1,"a":2}}'
    )
  )$result$requestState
  expired <- base64(
    as.character(
      json_line(
        list(
          target = request_target(
            json_message(
              pick_body()
            )
          ),
          answers = empty_object(),
          expires = as.numeric(
            Sys.time()
          ) -
            1
        )
      )
    )
  )
  refused <- list(
    code = -32602,
    message = "The requestState of the request is not one the server gave for this call, or it has expired."
  )

  expect_identical(
    settle(
      with_arguments(
        '{"kind":{"a":2,"b":1},"year":2025}',
        state
      )
    )$result$resultType,
    "input_required"
  )
  expect_identical(
    list(
      with_arguments(
        '{"year":2024,"kind":{"b":1,"a":2}}',
        state
      )$error,
      with_arguments(
        "{}",
        paste0(
          expired,
          ".",
          digest::hmac(
            front$state_key,
            expired,
            "sha256"
          )
        )
      )$error
    ),
    list(
      refused,
      refused
    )
  )
})

test_that("a 2026-07-28 call that asks what the client did not declare gets -32021", {
  expect_identical(
    settle(
      front_respond(
        pick_body(
          capabilities = empty_object()
        ),
        local_ask_front(),
        asking_peer()
      )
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
})

legacy_pick_body <- '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"pick","arguments":{}}}'

sent_after <- function(
  peer,
  count
) {
  for (round in seq_len(200)) {
    if (length(peer$sent) >= count) {
      break
    }
    later::run_now(
      0.01
    )
  }
  peer$sent[[count]]
}

test_that("a 2025-11-25 call that asks the client sends each request, then runs again with the answers", {
  front <- local_ask_front()
  peer <- asking_peer()

  response <- front_respond(
    legacy_pick_body,
    front,
    peer
  )
  first <- sent_after(
    peer,
    1
  )
  front_respond(
    answer_body(
      first$id,
      accepted(
        name = "Ada"
      )
    ),
    front,
    peer
  )
  second <- sent_after(
    peer,
    2
  )
  front_respond(
    answer_body(
      second$id,
      accepted(
        color = "teal"
      )
    ),
    front,
    peer
  )

  expect_identical(
    first[c(
      "method",
      "params"
    )],
    unclass(
      name_form()
    )
  )
  expect_identical(
    result_text(
      settle(
        response
      )
    ),
    "Ada teal"
  )
})

test_that("a 2025-11-25 call that asks the client fails when the client cannot answer", {
  failed <- function(peer, answer) {
    front <- local_ask_front()
    response <- front_respond(
      legacy_pick_body,
      front,
      peer
    )
    if (!is.null(answer)) {
      front_respond(
        answer_body(
          sent_after(
            peer,
            1
          )$id,
          error = answer
        ),
        front,
        peer
      )
    }
    settle(
      response
    )$result$content[[1]]$text
  }

  expect_identical(
    c(
      failed(
        asking_peer(),
        list(
          code = -1,
          message = "No form here."
        )
      ),
      failed(
        asking_peer(
          client = empty_object()
        ),
        NULL
      )
    ),
    c(
      "The client could not answer the request step1: No form here.",
      "The call needs the form mode of elicitation, which the client did not declare."
    )
  )
})

test_that("cancelling a 2025-11-25 call that waits for the client cancels its requests", {
  front <- local_ask_front()
  peer <- asking_peer()
  response <- front_respond(
    legacy_pick_body,
    front,
    peer
  )
  question <- sent_after(
    peer,
    1
  )

  front_respond(
    '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}',
    front,
    peer
  )

  expect_null(
    settle(
      response
    )
  )
  expect_identical(
    peer$sent[[2]]$params$requestId,
    question$id
  )
  expect_length(
    front$elicitations,
    0
  )
})

test_that("cancelling a 2025-11-25 call cancels only the requests the client has not answered", {
  front <- local_ask_front()
  local_mocked_bindings(
    in_worker = function(message, package, server, timeout, call) {
      promises::promise_resolve(
        list(
          jsonrpc = "2.0",
          id = 1,
          result = list(
            resultType = "input_required",
            inputRequests = list(
              name = unclass(
                name_form()
              ),
              nickname = unclass(
                name_form()
              )
            )
          )
        )
      )
    }
  )
  peer <- asking_peer()
  response <- front_respond(
    legacy_pick_body,
    front,
    peer
  )
  nickname <- sent_after(
    peer,
    2
  )
  front_respond(
    answer_body(
      peer$sent[[1]]$id,
      accepted(
        name = "Ada"
      )
    ),
    front,
    peer
  )

  suppressMessages(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}',
      front,
      peer
    )
  )

  expect_identical(
    lapply(
      peer$sent[-(1:2)],
      function(message) {
        message$params$requestId
      }
    ),
    list(
      nickname$id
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
  expect_null(
    settle(
      response
    )
  )
})

test_that("the front signs the requestState with MORDEW_STATE_KEY, or a random key", {
  withr::local_envvar(
    MORDEW_STATE_KEY = "s3cret"
  )
  expect_identical(
    new_front()$state_key,
    "s3cret"
  )
  for (unset in c(
    NA,
    ""
  )) {
    withr::local_envvar(
      MORDEW_STATE_KEY = unset
    )
    expect_match(
      new_front()$state_key,
      "^[0-9a-f]{64}$"
    )
  }
})

test_that("a request for roots needs the roots capability, and a state is tied to the URI of a resource", {
  expect_identical(
    input_needs(
      input_roots()
    ),
    list(
      need = "roots",
      required = list(
        roots = empty_object()
      )
    )
  )
  expect_match(
    request_target(
      list(
        method = "resources/read",
        params = list(
          uri = "runlog://latest"
        )
      )
    ),
    "^resources/read runlog://latest [0-9a-f]{64}$"
  )
})

test_that("input_sample() sends every parameter of sampling/createMessage it is given", {
  expect_identical(
    input_sample(
      "Write one sentence about a long run.",
      max_tokens = 200L,
      system_prompt = "You coach runners.",
      hints = "claude",
      cost_priority = 0.2,
      speed_priority = 0,
      intelligence_priority = 1,
      include_context = "none",
      temperature = 0.5,
      stop_sequences = "\n",
      metadata = list(
        team = "trail"
      )
    )$params,
    list(
      messages = list(
        list(
          role = "user",
          content = list(
            type = "text",
            text = "Write one sentence about a long run."
          )
        )
      ),
      maxTokens = 200L,
      systemPrompt = "You coach runners.",
      modelPreferences = list(
        hints = list(
          list(
            name = "claude"
          )
        ),
        costPriority = 0.2,
        speedPriority = 0,
        intelligencePriority = 1
      ),
      includeContext = "none",
      temperature = 0.5,
      stopSequences = list(
        "\n"
      ),
      metadata = list(
        team = "trail"
      )
    )
  )
})

test_that("input_sample() names the argument it refuses", {
  wrong <- list(
    list(list(message = NA), "`message` must be a string."),
    list(
      list(max_tokens = "x"),
      "`max_tokens` must be a whole number, 1 or more."
    ),
    list(
      list(max_tokens = NA),
      "`max_tokens` must be a whole number, 1 or more."
    ),
    list(
      list(max_tokens = c(1, 2)),
      "`max_tokens` must be a whole number, 1 or more."
    ),
    list(
      list(max_tokens = 0.5),
      "`max_tokens` must be a whole number, 1 or more."
    ),
    list(list(system_prompt = 1), "`system_prompt` must be a string."),
    list(list(hints = NA_character_), "`hints` must be strings."),
    list(
      list(cost_priority = 2),
      "`cost_priority` must be a number from 0 to 1."
    ),
    list(
      list(speed_priority = -1),
      "`speed_priority` must be a number from 0 to 1."
    ),
    list(
      list(intelligence_priority = "high"),
      "`intelligence_priority` must be a number from 0 to 1."
    ),
    list(
      list(include_context = "everything"),
      "`include_context` must be \"none\", \"thisServer\" or \"allServers\"."
    ),
    list(list(temperature = "hot"), "`temperature` must be a number."),
    list(list(stop_sequences = 1), "`stop_sequences` must be strings."),
    list(list(metadata = list(1)), "`metadata` must be a named list.")
  )
  for (case in wrong) {
    expect_error(
      do.call(
        input_sample,
        utils::modifyList(
          list(
            message = "Write."
          ),
          case[[1]]
        )
      ),
      case[[2]],
      fixed = TRUE
    )
  }
})

test_that("a request that includes context needs the context capability of sampling", {
  with_context <- input_sample(
    "Write.",
    include_context = "thisServer"
  )

  expect_identical(
    c(
      input_supported(
        with_context,
        list(
          sampling = empty_object()
        )
      ),
      input_supported(
        with_context,
        list(
          sampling = list(
            context = empty_object()
          )
        )
      )
    ),
    c(
      FALSE,
      TRUE
    )
  )
  expect_identical(
    input_needs(
      with_context
    ),
    list(
      need = "sampling with context",
      required = list(
        sampling = list(
          context = empty_object()
        )
      )
    )
  )
})
