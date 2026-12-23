fake_chat <- function() {
  chat <- new.env()
  chat$get_system_prompt <- function() {
    "You answer questions about running."
  }
  chat$set_system_prompt <- function(value) {
    chat$system_prompt <- value
  }
  chat$set_tools <- function(tools) {
    chat$tools <- tools
  }
  chat
}

test_that("ellmer_tools() turns the server's tools into ellmer tools", {
  skip_if_not_installed(
    "ellmer"
  )
  skip_if_not_installed(
    "processx"
  )
  local_mordew_lib()
  connection <- start_server(
    "runlog",
    local_tool_package()
  )
  withr::defer(
    client_stop(
      connection
    )
  )

  tools <- ellmer_tools(
    connection
  )

  expect_equal(
    vapply(
      tools,
      function(tool) {
        tool@name
      },
      character(1)
    ),
    c(
      "echo",
      "fail_always"
    )
  )
  expect_equal(
    tools[[1]]@arguments@properties$text@json,
    list(
      type = "string",
      description = "Text to send back."
    )
  )
  expect_true(
    tools[[1]]@arguments@properties$text@required
  )
  expect_equal(
    tools[[1]](
      text = "trail"
    ),
    "trail"
  )
  expect_error(
    tools[[2]](),
    "No runs today."
  )
})

test_that("ellmer_tool() sends parameters named tool and client as arguments", {
  skip_if_not_installed(
    "ellmer"
  )
  sent <- NULL
  local_mocked_bindings(
    request_tool = function(
      client,
      tool,
      args
    ) {
      sent <<- list(
        client,
        tool,
        args
      )
      list(
        content = list(
          list(
            type = "text",
            text = "Brushed."
          )
        )
      )
    }
  )
  brush <- ellmer_tool(
    list(
      name = "brush",
      description = "Brushes the shoes of a client.",
      inputSchema = list(
        type = "object",
        properties = list(
          tool = list(
            type = "string",
            description = "What to brush with."
          ),
          client = list(
            type = "string",
            description = "Whose shoes."
          )
        ),
        required = list(
          "tool",
          "client"
        )
      )
    ),
    "the session"
  )

  expect_identical(
    brush(
      tool = "soft brush",
      client = "Ada"
    ),
    "Brushed."
  )
  expect_identical(
    sent,
    list(
      "the session",
      "brush",
      list(
        tool = "soft brush",
        client = "Ada"
      )
    )
  )
})

test_that("tool_text() tells the model about an image it cannot see", {
  expect_equal(
    tool_text(
      list(
        content = list(
          list(
            type = "text",
            text = "Runs per month."
          ),
          list(
            type = "image",
            data = "iVBORw0KGgo=",
            mimeType = "image/png"
          )
        )
      )
    ),
    paste0(
      "Runs per month.\n",
      "[The tool returned an image/png image, which ellmer sends to the ",
      "model as text only.]"
    )
  )
})

test_that("tool_text() names each kind of block for what it is", {
  expect_identical(
    tool_text(
      list(
        content = list(
          list(
            type = "audio",
            data = "UklGRg==",
            mimeType = "audio/wav"
          ),
          list(
            type = "resource_link",
            uri = "runlog://runs/2024",
            name = "runs"
          ),
          list(
            type = "resource",
            resource = list(
              uri = "runlog://notes",
              text = "Tired."
            )
          ),
          list(
            type = "resource",
            resource = list(
              uri = "runlog://chart",
              blob = "iVBORw=="
            )
          )
        )
      )
    ),
    paste(
      "[The tool returned audio/wav audio, which ellmer sends to the model as text only.]",
      "[The tool returned a link to the resource runlog://runs/2024.]",
      "Tired.",
      "[The tool returned the resource runlog://chart, which ellmer sends to the model as text only.]",
      sep = "\n"
    )
  )
})

test_that("run_dev() needs a chat before it starts the server, and adds the instructions once", {
  started <- FALSE
  local_mocked_bindings(
    start_server = function(...) {
      started <<- TRUE
    }
  )
  chat <- new.env()
  chat$get_system_prompt <- function() {
    chat$system_prompt
  }
  chat$set_system_prompt <- function(value) {
    chat$system_prompt <- paste(
      value,
      collapse = "\n\n"
    )
  }

  expect_error(
    run_dev(
      mordew_wd = local_runlog()
    ),
    "`chat` is needed with the ellmer client: an ellmer chat, such as `ellmer::chat_anthropic()`.",
    fixed = TRUE
  )
  expect_false(
    started
  )
  add_instructions(
    chat,
    "Answers about runs."
  )
  add_instructions(
    chat,
    "Answers about runs."
  )
  expect_identical(
    chat$system_prompt,
    "Answers about runs."
  )
})

test_that("run_dev() chats with the development version of the package", {
  skip_if_not_installed(
    "ellmer"
  )
  skip_if_not_installed(
    "processx"
  )
  local_mordew_lib()
  path <- local_tool_package()
  chat <- fake_chat()
  local_mocked_bindings(
    live_console = function(chat, quiet = FALSE) {
      chat$echoed <- chat$tools[[1]](
        text = "trail"
      )
    },
    .package = "ellmer"
  )

  run_dev(
    chat = chat,
    mordew_wd = path
  )

  expect_equal(
    chat$echoed,
    "trail"
  )
  expect_equal(
    chat$system_prompt,
    c(
      "You answer questions about running.",
      "TODO: describe what this server does, and when the model should use its tools."
    )
  )
})

test_that("run_dev() can open ellmer's browser UI", {
  skip_if_not_installed(
    "ellmer"
  )
  skip_if_not_installed(
    "processx"
  )
  local_mordew_lib()
  chat <- fake_chat()
  local_mocked_bindings(
    live_browser = function(chat, quiet = FALSE) {
      chat$ui <- "browser"
    },
    .package = "ellmer"
  )

  run_dev(
    chat = chat,
    ui = "browser",
    mordew_wd = local_tool_package()
  )

  expect_equal(
    chat$ui,
    "browser"
  )
})

test_that("run_dev() gives the command of a Claude Code session on the development server", {
  path <- local_runlog()

  expect_message(
    command <- run_dev(
      client = "claude",
      mordew_wd = path
    ),
    "claude --tools"
  )

  config <- sub(
    ".* --mcp-config \"?([^ \"]+)\"? .*",
    "\\1",
    command
  )
  expect_identical(
    command,
    command_line(
      c(
        "claude",
        claude_args(
          "runlog",
          config
        )
      )
    )
  )
  expect_identical(
    jsonlite::read_json(
      config
    )$mcpServers$runlog,
    list(
      command = rscript(),
      args = as.list(
        server_args(
          "runlog",
          normalizePath(
            path
          )
        )
      )
    )
  )
})
