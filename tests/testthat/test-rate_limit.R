completion_request <- list(
  jsonrpc = "2.0",
  id = 1,
  method = "completion/complete"
)

test_that("rate limits refuse the completion requests beyond their rate per second", {
  limits <- rate_limits(
    2,
    10,
    20
  )

  expect_null(
    limited_response(
      completion_request,
      limits
    )
  )
  expect_null(
    limited_response(
      completion_request,
      limits
    )
  )
  expect_equal(
    limited_response(
      completion_request,
      limits
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32603,
        message = "Too many completion requests: retry later."
      )
    )
  )
  completions <- limits[["completion/complete"]]
  completions$times <- completions$times - 1
  expect_null(
    limited_response(
      completion_request,
      limits
    )
  )
})

test_that("rate limits refuse the tool calls beyond their rate per second with an error result", {
  expect_equal(
    limited_response(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call"
      ),
      rate_limits(
        10,
        0,
        20
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "Too many tool calls: retry later."
          )
        ),
        isError = TRUE
      )
    )
  )
})

test_that("rate limits let the tool calls through up to their rate, and refuse the next one", {
  limits <- rate_limits(
    10,
    2,
    20
  )
  call <- list(
    jsonrpc = "2.0",
    id = 1,
    method = "tools/call"
  )

  expect_null(
    limited_response(
      call,
      limits
    )
  )
  expect_null(
    limited_response(
      call,
      limits
    )
  )
  expect_true(
    limited_response(
      call,
      limits
    )$result$isError
  )
})

test_that("rate limits count the requests of each session on their own", {
  limits <- rate_limits(
    10,
    1,
    20
  )
  call <- list(
    jsonrpc = "2.0",
    id = 1,
    method = "tools/call"
  )

  expect_null(
    limited_response(
      call,
      limits,
      "a"
    )
  )
  expect_true(
    limited_response(
      call,
      limits,
      "a"
    )$result$isError
  )
  expect_null(
    limited_response(
      call,
      limits,
      "b"
    )
  )
  expect_null(
    limited_response(
      call,
      limits
    )
  )
  expect_true(
    limited_response(
      call,
      limits
    )$result$isError
  )
})

test_that("rate limits let the other requests through", {
  limits <- rate_limits(
    0,
    0,
    20
  )

  expect_null(
    limited_response(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "prompts/list"
      ),
      limits
    )
  )
  expect_null(
    limited_response(
      "completion/complete",
      limits
    )
  )
  expect_null(
    limited_response(
      completion_request,
      NULL
    )
  )
})

test_that("rate limits share one limit between the task requests", {
  limits <- rate_limits(
    10,
    10,
    1
  )
  task_request <- function(
    method
  ) {
    limited_response(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = method
      ),
      limits
    )
  }

  expect_null(
    task_request(
      "tasks/get"
    )
  )
  expect_equal(
    task_request(
      "tasks/cancel"
    )$error,
    list(
      code = -32603,
      message = "Too many task requests: retry later."
    )
  )
  expect_equal(
    task_request(
      "tasks/update"
    )$error$message,
    "Too many task requests: retry later."
  )
})
