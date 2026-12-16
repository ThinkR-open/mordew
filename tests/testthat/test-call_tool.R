test_that("call_tool() calls a tool of the installed package over stdio", {
  skip_if_not_installed(
    "processx"
  )
  local_install(
    local_tool_package()
  )

  expect_equal(
    call_tool(
      "echo",
      list(
        text = "trail"
      ),
      package = "runlog"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "trail"
        )
      ),
      isError = FALSE
    )
  )
})

test_that("call_tool() serves the development version of a package loaded from source", {
  skip_if_not_installed(
    "processx"
  )
  path <- local_tool_package()
  tools <- file.path(
    path,
    "R",
    "tools.R"
  )
  writeLines(
    sub(
      "^  text$",
      "  toupper(text)",
      readLines(
        tools
      )
    ),
    tools
  )
  local_dev_package(
    path
  )

  expect_equal(
    call_tool(
      "echo",
      list(
        text = "road"
      ),
      package = "runlog"
    )$content[[1]]$text,
    "ROAD"
  )
})

test_that("call_tool() fails on a protocol error", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_error(
    call_tool(
      "nope",
      package = "runlog"
    ),
    "Unknown tool: nope"
  )
})

test_that("call_tool() answers ask() and @mcpSample as the user, the model and the roots it is given", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Plan a run",
        "#'",
        "#' Plans a run with the user, the model and the roots of the client.",
        "#'",
        "#' @param idea The idea of the model.",
        "#'",
        "#' @mcpTool",
        "#' @mcpType idea type_string()",
        "#' @mcpReturns text",
        "#' @mcpSample idea Suggest a run.",
        "plan_run <- function(idea) {",
        "  answers <- mordew::ask(",
        "    note = mordew::input_form(\"Note?\", note = mordew::type_string()),",
        "    name = mordew::input_sample(\"Name the run.\"),",
        "    roots = mordew::input_roots()",
        "  )",
        "  paste(",
        "    idea,",
        "    answers$note$content$note,",
        "    answers$name$content$text,",
        "    answers$roots$roots[[1]]$uri",
        "  )",
        "}"
      )
    )
  )

  expect_identical(
    call_tool(
      "plan_run",
      package = "runlog",
      answer = list(
        note = "Easy."
      ),
      sample = "Hill repeats.",
      roots = "file:///runs"
    )$content[[1]]$text,
    "Hill repeats. Easy. Hill repeats. file:///runs"
  )
})

test_that("call_tool() answers the questions of a tool as the user would", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Note a run",
        "#'",
        "#' Adds the note of the user to a run.",
        "#'",
        "#' @param run_id ID of the run.",
        "#' @param note Note on the run.",
        "#'",
        "#' @mcpTool",
        "#' @mcpType run_id type_integer()",
        "#' @mcpType note type_string()",
        "#' @mcpReturns text",
        "#' @mcpConfirm Add a note to run {run_id}?",
        "#' @mcpElicit note",
        "note_run <- function(run_id, note) {",
        "  paste0(\"Run \", run_id, \": \", note)",
        "}"
      )
    )
  )
  note <- function(answer) {
    call_tool(
      "note_run",
      list(
        run_id = 12
      ),
      package = "runlog",
      answer = answer
    )$content[[1]]$text
  }

  expect_identical(
    c(
      note(
        list(
          note = "Tired legs."
        )
      ),
      note(
        "decline"
      ),
      note(
        NULL
      )
    ),
    c(
      "Run 12: Tired legs.",
      "The user declined to run the tool.",
      "The tool `note_run` asks the user before it runs, and the client cannot ask."
    )
  )
})

test_that("the test helpers ask for the package when they are not run in the tests of one", {
  withr::local_envvar(
    TESTTHAT_PKG = ""
  )

  for (helper in list(
    function() {
      call_tool(
        "echo"
      )
    },
    function() {
      read_resource(
        "runlog://surfaces"
      )
    },
    function() {
      get_prompt(
        "review_run"
      )
    },
    function() {
      expect_tool_schema(
        "echo"
      )
    },
    function() {
      expect_structured_output(
        "echo"
      )
    },
    function() {
      expect_hostile_safe(
        "echo"
      )
    },
    function() {
      check_tools()
    }
  )) {
    expect_error(
      helper(),
      "`package` is empty: outside the tests of a package, give the name of the package to serve.",
      fixed = TRUE
    )
  }
})

test_that("the clients wait longer by default than the server lets a call run", {
  waits <- vapply(
    list(
      call_tool,
      read_resource,
      get_prompt,
      mcp_client,
      expect_hostile_safe,
      run_dev,
      start_server,
      stdio_client
    ),
    function(fun) {
      formals(
        fun
      )$timeout
    },
    numeric(1)
  )

  expect_true(
    all(
      waits >
        formals(
          run_mcp_server
        )$timeout
    )
  )
})
