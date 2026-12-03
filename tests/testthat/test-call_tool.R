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

test_that("call_tool() reads the result of the MCP Inspector", {
  skip_on_os(
    "windows"
  )
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()
  local_fake_npx(
    withr::local_tempdir()
  )

  expect_identical(
    call_tool(
      "fastest_runs",
      list(
        n = 3,
        type = "interval"
      ),
      package = "runlog",
      client = "inspector"
    ),
    c(
      jsonlite::read_json(
        test_path(
          "fixtures",
          "inspector-call.json"
        )
      ),
      list(
        isError = FALSE
      )
    )
  )
})

test_that("call_tool() runs the MCP Inspector without Node's compile cache", {
  skip_on_os(
    "windows"
  )
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()
  record <- withr::local_tempdir()
  local_fake_command(
    "npx",
    c(
      paste(
        "echo \"$NODE_DISABLE_COMPILE_CACHE\" >",
        shQuote(
          file.path(
            record,
            "cache"
          )
        )
      ),
      print_fixture(
        "inspector-call.json"
      )
    )
  )

  call_tool(
    "fastest_runs",
    list(
      n = 3,
      type = "interval"
    ),
    package = "runlog",
    client = "inspector"
  )

  expect_identical(
    readLines(
      file.path(
        record,
        "cache"
      )
    ),
    "1"
  )
})

test_that("call_tool() starts the server from the MCP Inspector", {
  skip_on_os(
    "windows"
  )
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()
  record <- withr::local_tempdir()
  local_fake_npx(
    record
  )

  call_tool(
    "fastest_runs",
    list(
      n = 3,
      type = "interval"
    ),
    package = "runlog",
    client = "inspector"
  )

  expect_identical(
    readLines(
      file.path(
        record,
        "args"
      )
    ),
    c(
      "-y",
      "@modelcontextprotocol/inspector@2.16.0",
      "--cli",
      "--method",
      "tools/call",
      "--tool-name",
      "fastest_runs",
      "--tool-args-json",
      '{"n":3,"type":"interval"}',
      "--",
      rscript(),
      server_args(
        "runlog",
        find.package(
          "runlog"
        )
      )
    )
  )
})

test_that("call_tool() stops with the error of the MCP Inspector", {
  skip_on_os(
    "windows"
  )
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()
  local_fake_npx(
    withr::local_tempdir(),
    output = NULL,
    stderr = '{"error":{"code":"tool_not_found","message":"Tool \'nope\' not found on server."}}',
    status = 5
  )

  expect_error(
    call_tool(
      "nope",
      package = "runlog",
      client = "inspector"
    ),
    "Tool 'nope' not found on server.",
    fixed = TRUE
  )
})

test_that("call_tool() gets the same result through the MCP Inspector", {
  skip_on_cran()
  skip_on_os(
    "windows"
  )
  skip_if_not_installed(
    "processx"
  )
  skip_if_not(
    nzchar(
      Sys.which(
        "npx"
      )
    ),
    "npx is not installed"
  )
  local_dev_package()

  expect_identical(
    call_tool(
      "echo",
      list(
        text = "trail"
      ),
      package = "runlog",
      client = "inspector"
    ),
    call_tool(
      "echo",
      list(
        text = "trail"
      ),
      package = "runlog"
    )
  )
})

test_that("call_tool() refuses the MCP Inspector on Windows", {
  local_mocked_bindings(
    on_windows = function() {
      TRUE
    }
  )

  expect_error(
    call_tool(
      "echo",
      package = "runlog",
      client = "inspector"
    ),
    "The MCP Inspector client is not supported on Windows yet.",
    fixed = TRUE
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
