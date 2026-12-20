subscription_resources <- list(
  "runlog://surfaces" = list(
    fun = "surfaces",
    resource = list(
      uri = "runlog://surfaces",
      name = "surfaces"
    )
  ),
  "runlog://runs/{run_id}" = list(
    fun = "run",
    resource = list(
      uriTemplate = "runlog://runs/{run_id}",
      name = "run"
    )
  )
)

subscription_body <- function(
  method,
  params
) {
  as.character(
    json_line(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = paste0(
          "resources/",
          method
        ),
        params = params
      )
    )
  )
}

subscription <- function(
  method,
  params,
  peer = new_peer(
    "s1"
  )
) {
  front_respond(
    subscription_body(
      method,
      params
    ),
    new_front(
      resources = subscription_resources
    ),
    peer
  )
}

update_text <- '{"key":"k1","method":"notifications/resources/updated","params":{"uri":"runlog://surfaces"}}'

update_message <- list(
  jsonrpc = "2.0",
  method = "notifications/resources/updated",
  params = list(
    uri = "runlog://surfaces"
  )
)

test_that("resources/subscribe keeps the URI in the session, until resources/unsubscribe", {
  peer <- new_peer(
    "s1"
  )

  answers <- list(
    subscription(
      "subscribe",
      list(
        uri = "runlog://surfaces"
      ),
      peer
    ),
    subscription(
      "subscribe",
      list(
        uri = "runlog://runs/12"
      ),
      peer
    ),
    subscription(
      "subscribe",
      list(
        uri = "runlog://surfaces"
      ),
      peer
    )
  )
  subscribed <- peer$session$subscriptions
  subscription(
    "unsubscribe",
    list(
      uri = "runlog://surfaces"
    ),
    peer
  )

  expect_identical(
    unique(
      answers
    ),
    list(
      list(
        jsonrpc = "2.0",
        id = 1L,
        result = empty_object()
      )
    )
  )
  expect_identical(
    subscribed,
    c(
      "runlog://surfaces",
      "runlog://runs/12"
    )
  )
  expect_identical(
    peer$session$subscriptions,
    "runlog://runs/12"
  )
})

test_that("resources/subscribe answers an error for bad params, an unknown resource or no session", {
  expect_identical(
    lapply(
      list(
        subscription(
          "subscribe",
          list(
            uri = 12
          )
        ),
        subscription(
          "subscribe",
          "runlog://surfaces"
        ),
        subscription(
          "subscribe",
          list(
            uri = "runlog://shoes"
          )
        ),
        subscription(
          "subscribe",
          list(
            uri = "runlog://surfaces"
          ),
          new_peer()
        )
      ),
      function(response) {
        response$error
      }
    ),
    list(
      list(
        code = -32602,
        message = "Invalid params"
      ),
      list(
        code = -32602,
        message = "Invalid params"
      ),
      list(
        code = -32002,
        message = "Resource not found: runlog://shoes"
      ),
      list(
        code = -32603,
        message = "The server keeps the subscriptions of a session, and this request has none."
      )
    )
  )
})

test_that("resources/unsubscribe takes a URI the server no longer knows", {
  expect_identical(
    subscription(
      "unsubscribe",
      list(
        uri = "runlog://shoes"
      )
    )$result,
    empty_object()
  )
})

test_that("forward_message() sends a resource update to each session subscribed to it", {
  front <- new_front()
  notified <- list()
  subscriptions <- list(
    s1 = "runlog://surfaces",
    s2 = "runlog://runs/12",
    s3 = c(
      "runlog://runs/12",
      "runlog://surfaces"
    )
  )
  for (id in names(subscriptions)) {
    front$sessions[[id]] <- list2env(
      list(
        subscriptions = subscriptions[[id]],
        notify = local({
          session <- id
          function(message) {
            notified[[session]] <<- message
          }
        })
      )
    )
  }
  front$calls$k1 <- list(
    send = function(message) {
      notified$caller <<- message
    }
  )

  forward_message(
    front,
    update_text
  )

  expect_identical(
    notified,
    list(
      s1 = update_message,
      s3 = update_message
    )
  )
})

test_that("notify_resource_updated() checks its URI, and sends nothing outside a server", {
  expect_error(
    notify_resource_updated(
      12
    ),
    "`uri` must be a string.",
    fixed = TRUE
  )
  expect_null(
    notify_resource_updated(
      "runlog://surfaces"
    )
  )
})

test_that("notify_resource_updated() sends the URI to the front", {
  socket <- local_worker_call()

  notify_resource_updated(
    "runlog://surfaces"
  )

  expect_identical(
    received(
      socket
    ),
    update_text
  )
})

test_that("serve_stdio() writes the updates of the resources the client subscribed to", {
  front <- new_front(
    resources = subscription_resources
  )
  written <- character()
  serve_stdio(
    lines_input(
      subscription_body(
        "subscribe",
        list(
          uri = "runlog://surfaces"
        )
      )
    ),
    function(line) {
      written <<- c(
        written,
        line
      )
    },
    front
  )
  front$calls$k1 <- new.env()

  forward_message(
    front,
    update_text
  )

  expect_identical(
    written,
    c(
      '{"jsonrpc":"2.0","id":1,"result":{}}',
      as.character(
        json_line(
          update_message
        )
      )
    )
  )
})

test_that("handle_http() keeps the subscriptions for the session, and drops their updates until a GET listens", {
  front <- new_front(
    server = list(
      name = "runlog",
      version = "1"
    ),
    resources = subscription_resources
  )
  id <- start_session(
    front
  )
  handle_http(
    http_request(
      subscription_body(
        "subscribe",
        list(
          uri = "runlog://surfaces"
        )
      ),
      headers = list(
        "mcp-session-id" = id
      )
    ),
    front
  )
  front$calls$k1 <- new.env()

  expect_no_error(
    forward_message(
      front,
      update_text
    )
  )
  expect_identical(
    front$sessions[[id]]$subscriptions,
    "runlog://surfaces"
  )
})

test_that("a tool call tells the sessions subscribed to a resource that it changed", {
  skip_if_not_installed(
    "mirai"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        eval(
          formals(
            local_tool_package
          )$tools
        ),
        "",
        "#' Add a surface",
        "#'",
        "#' Adds a surface a run can be on.",
        "#'",
        "#' @mcpTool",
        "#' @mcpReturns text",
        "add_surface <- function() {",
        "  mordew::notify_resource_updated(\"runlog://surfaces\")",
        "  \"Added.\"",
        "}"
      )
    )
  )
  local_workers(
    1,
    "runlog"
  )
  front <- package_front(
    "runlog",
    1,
    60,
    0,
    10,
    10,
    8,
    20
  )
  withr::defer(
    close(
      front$channel$socket
    )
  )
  notified <- list()
  front$sessions$s1 <- list2env(
    list(
      notify = function(message) {
        notified[[length(notified) + 1]] <<- message
      }
    )
  )
  front_respond(
    subscription_body(
      "subscribe",
      list(
        uri = "runlog://surfaces"
      )
    ),
    front,
    new_peer(
      "s1",
      session = front$sessions$s1
    )
  )

  response <- wait_for(
    front_respond(
      '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"add_surface"}}',
      front,
      new_peer(
        "s2"
      )
    )
  )

  expect_identical(
    notified,
    list(
      update_message
    )
  )
  expect_identical(
    response$result$content[[1]]$text,
    "Added."
  )
})

listening_peer <- function() {
  peer <- new_peer(
    "stdio"
  )
  peer$sent <- list()
  peer$send <- function(message) {
    peer$sent[[length(peer$sent) + 1]] <- message
  }
  peer
}

listen_front <- function() {
  front <- new_front(
    runlog_server,
    resources = subscription_resources
  )
  front$calls$k1 <- list(
    send = ignore_message
  )
  front
}

subscribed_update <- update_message
subscribed_update$params[["_meta"]] <- list(
  "io.modelcontextprotocol/subscriptionId" = 1L
)

test_that("2026-07-28 subscriptions/listen acknowledges the resources it watches, then sends their updates with the ID of the subscription", {
  front <- listen_front()
  peer <- listening_peer()

  response <- front_respond(
    modern_request(
      "subscriptions/listen",
      '"notifications":{"toolsListChanged":true,"resourceSubscriptions":["runlog://surfaces","runlog://nothing"]},'
    ),
    front,
    peer
  )
  forward_message(
    front,
    update_text
  )

  expect_true(
    promises::is.promise(
      response
    )
  )
  expect_identical(
    peer$sent,
    list(
      list(
        jsonrpc = "2.0",
        method = "notifications/subscriptions/acknowledged",
        params = list(
          notifications = list(
            resourceSubscriptions = list(
              "runlog://surfaces"
            )
          ),
          `_meta` = list(
            "io.modelcontextprotocol/subscriptionId" = 1L
          )
        )
      ),
      subscribed_update
    )
  )
})

test_that("serve_stdio() ends a 2026-07-28 subscriptions/listen when its input closes", {
  written <- character()
  front <- listen_front()
  give_up <- later::later(
    function() {
      for (subscription in front$listeners) {
        subscription$cancel()
      }
    },
    5
  )
  withr::defer(
    give_up()
  )
  started <- Sys.time()

  serve_stdio(
    lines_input(
      modern_request(
        "subscriptions/listen",
        '"notifications":{"resourceSubscriptions":["runlog://surfaces"]},'
      )
    ),
    function(line) {
      written <<- c(
        written,
        line
      )
    },
    front
  )

  expect_lt(
    as.numeric(
      difftime(
        Sys.time(),
        started,
        units = "secs"
      )
    ),
    3
  )
  expect_length(
    written,
    1
  )
})

test_that("2026-07-28 subscriptions/listen refuses a filter that is missing or malformed", {
  for (params in c(
    "",
    '"notifications":[],',
    '"notifications":{"resourceSubscriptions":"runlog://surfaces"},',
    '"notifications":{"taskIds":[1]},'
  )) {
    expect_identical(
      front_text(
        modern_request(
          "subscriptions/listen",
          params
        ),
        listen_front()
      ),
      '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"Invalid params"}}'
    )
  }
})

test_that("2026-07-28 subscriptions/listen ends when the client cancels it over stdio", {
  front <- listen_front()
  peer <- listening_peer()
  response <- front_respond(
    modern_request(
      "subscriptions/listen",
      '"notifications":{"resourceSubscriptions":["runlog://surfaces"]},'
    ),
    front,
    peer
  )

  expect_message(
    front_respond(
      '{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":1}}',
      front,
      peer
    ),
    "Request 1 cancelled."
  )
  forward_message(
    front,
    update_text
  )

  expect_null(
    wait_for(
      response
    )
  )
  expect_length(
    peer$sent,
    1
  )
})
