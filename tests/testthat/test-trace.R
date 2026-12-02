test_that("trace_context() gives a tool the OpenTelemetry trace context of its request", {
  script <- withr::local_tempfile(
    fileext = ".R"
  )
  writeLines(
    c(
      "mordew::mcp_server(",
      "  \"tracer\",",
      "  \"1.0.0\",",
      "  \"Traces.\",",
      "  tools = list(",
      "    mordew::mcp_tool(",
      "      \"trace\",",
      "      function() unlist(mordew::trace_context()),",
      "      \"Trace\",",
      "      \"Gives the trace context.\",",
      "      tags = \"@mcpReturns text\"",
      "    )",
      "  )",
      ")"
    ),
    script
  )

  expect_identical(
    worker_respond(
      '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"trace","arguments":{},"_meta":{"traceparent":"00-0af7651916cd43dd8448eb211c80319c-00f067aa0ba902b7-01","tracestate":"runlog=1","progressToken":3}}}',
      script,
      runlog_server,
      .libPaths()
    )$result$content[[1]]$text,
    "00-0af7651916cd43dd8448eb211c80319c-00f067aa0ba902b7-01\nrunlog=1"
  )
  expect_null(
    trace_context()
  )
})

test_that("request_trace() gives no trace context for a request whose params are not an object", {
  for (params in c('"abc"', "5", "[1]")) {
    expect_null(
      request_trace(
        paste0(
          '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":',
          params,
          "}"
        )
      )
    )
  }
})
