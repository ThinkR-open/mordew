test_that("stream_tool_calls() reads the tool calls of a Claude Code stream", {
  expect_identical(
    stream_tool_calls(
      readLines(
        test_path(
          "fixtures",
          "claude-stream.jsonl"
        ),
        encoding = "UTF-8"
      ),
      "runlog"
    ),
    list(
      tool_call(
        "fastest_runs",
        n = 3L,
        type = "interval"
      )
    )
  )
})

test_that("stream_tool_calls() skips the lines of a stream that are not JSON objects", {
  expect_identical(
    stream_tool_calls(
      c(
        "",
        "Warning: the session is slow to start.",
        readLines(
          test_path(
            "fixtures",
            "claude-stream.jsonl"
          ),
          encoding = "UTF-8"
        ),
        "5"
      ),
      "runlog"
    ),
    list(
      tool_call(
        "fastest_runs",
        n = 3L,
        type = "interval"
      )
    )
  )
})

test_that("stream_tool_calls() skips a content that is a string, and keeps the tools of the package only", {
  expect_identical(
    stream_tool_calls(
      c(
        '{"type":"user","message":{"role":"user","content":"Show me my runs."}}',
        '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"mcp__runlog__get_runs","input":{"year":2024}}]}}',
        '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"mcp__other__mcp__runlog__get_runs","input":{}}]}}',
        '{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Read","input":{}}]}}'
      ),
      "runlog"
    ),
    list(
      list(
        tool = "get_runs",
        args = list(
          year = 2024L
        )
      )
    )
  )
})
