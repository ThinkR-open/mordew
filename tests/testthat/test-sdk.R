roxygen_entries <- function(
  lines
) {
  roxygen2::roc_proc_text(
    registry_roclet(),
    paste(
      lines,
      collapse = "\n"
    )
  )
}

longest_tags <- c(
  "@mcpType n type_integer(min = 1, max = 50)",
  "@mcpType type type_enum(c(\"easy\", \"long\"), required = FALSE)",
  "@mcpReturns text",
  "@mcpReadOnly"
)

test_that("mcp_tool() declares a tool in code as the roxygen tags do, with the function itself", {
  longest <- function(n, type = NULL) {
    n
  }

  from_code <- mcp_tool(
    "longest_runs",
    longest,
    "Longest runs",
    "Returns the n longest runs.",
    params = c(
      n = "Number of runs.",
      type = "Type of run."
    ),
    tags = longest_tags
  )

  expect_identical(
    from_code[-1],
    roxygen_entries(
      c(
        "#' Longest runs",
        "#'",
        "#' Returns the n longest runs.",
        "#' @param n Number of runs.",
        "#' @param type Type of run.",
        "#' @mcpTool",
        paste(
          "#'",
          longest_tags
        ),
        "longest_runs <- function(n, type = NULL) n"
      )
    )$tools$longest_runs[-1]
  )
  expect_identical(
    from_code$fun,
    longest
  )
})

test_that("mcp_resource() and mcp_prompt() declare a resource and a prompt in code as the roxygen tags do", {
  runs <- function(year) {
    year
  }
  review <- function(run_id) {
    run_id
  }
  roxygen <- roxygen_entries(
    c(
      "#' Runs of a year",
      "#'",
      "#' The runs of one year.",
      "#' @param year The year.",
      "#' @mcpResource runlog://runs/{year}",
      "#' @mcpReturns json",
      "runs <- function(year) year",
      "",
      "#' Review a run",
      "#'",
      "#' Asks for a review of one run.",
      "#' @param run_id ID of the run.",
      "#' @mcpPrompt",
      "review_run <- function(run_id) run_id"
    )
  )

  expect_identical(
    mcp_resource(
      "runs",
      "runlog://runs/{year}",
      runs,
      "Runs of a year",
      "The runs of one year.",
      params = c(
        year = "The year."
      ),
      tags = "@mcpReturns json"
    )[-1],
    roxygen$resources[["runlog://runs/{year}"]][-1]
  )
  expect_identical(
    mcp_prompt(
      "review_run",
      review,
      "Review a run",
      "Asks for a review of one run.",
      params = c(
        run_id = "ID of the run."
      )
    )[-1],
    roxygen$prompts$review_run[-1]
  )
})

test_that("mcp_tool() takes a name, a function and roxygen tags", {
  expect_error(
    mcp_tool(
      "longest_runs",
      "longest",
      "Longest runs",
      "Returns the n longest runs."
    ),
    "`fun` must be a function.",
    fixed = TRUE
  )
  expect_error(
    mcp_tool(
      c(
        "a",
        "b"
      ),
      identity,
      "Longest runs",
      "Returns the n longest runs."
    ),
    "`name` must be a string.",
    fixed = TRUE
  )
  expect_error(
    mcp_tool(
      "longest_runs",
      identity,
      "Longest runs",
      "Returns the n longest runs.",
      tags = "mcpReturns text"
    ),
    "`tags` must be roxygen tags, each starting with `@`.",
    fixed = TRUE
  )
})

test_that("mcp_server() and the entries written in code check their arguments as the roclet does", {
  echo <- function(...) {
    mcp_tool(
      "echo",
      function(text) text,
      ...,
      params = c(
        text = "Text to send back."
      ),
      tags = c(
        "@mcpType text type_string()",
        "@mcpReturns text"
      )
    )
  }
  wrong <- list(
    list(
      quote(mcp_server(NULL, "1.0.0", "Greets.")),
      "`name` must be a string."
    ),
    list(
      quote(mcp_server("greeter", 1, "Greets.")),
      "`version` must be a string."
    ),
    list(
      quote(mcp_server("greeter", "1.0.0", NULL)),
      "`instructions` must be a string."
    ),
    list(
      quote(mcp_server("greeter", "1.0.0", "Greets.", skills = "nonexistent")),
      "`skills` must be the path of a folder."
    ),
    list(
      quote(mcp_server(
        "greeter",
        "1.0.0",
        "Greets.",
        tools = echo("Echo", "Sends the text back.")
      )),
      "`tools` must be a list of entries made by `mcp_tool()`."
    ),
    list(
      quote(echo("Echo\n\nsecond", "Sends the text back.")),
      "`title` must be one line of text."
    ),
    list(
      quote(mcp_prompt(
        "a b",
        function() "Review.",
        "Review",
        "Asks for a review."
      )),
      "`name` must be a syntactic name, as the name of a function is."
    ),
    list(
      quote(mcp_prompt(
        "",
        function() "Review.",
        "Review",
        "Asks for a review."
      )),
      "`name` must be a syntactic name, as the name of a function is."
    ),
    list(
      quote(mcp_prompt(
        "review",
        function(x) "Review.",
        "Review",
        "Asks for a review.",
        params = c(x = "")
      )),
      "`params` must be a named character vector of descriptions, none empty."
    )
  )

  for (case in wrong) {
    expect_error(
      eval(
        case[[1]]
      ),
      case[[2]],
      fixed = TRUE
    )
  }
  expect_identical(
    echo(
      "Echo",
      "Sends the text back.\n\nAs it came."
    )$tool$description,
    "Sends the text back.\n\nAs it came."
  )
})

test_that("mcp_server() gathers the tools, resources and prompts of a server written in code", {
  tool <- mcp_tool(
    "echo",
    function(text) text,
    "Echo",
    "Sends the text back.",
    params = c(
      text = "Text to send back."
    ),
    tags = c(
      "@mcpType text type_string()",
      "@mcpReturns text"
    )
  )
  server <- mcp_server(
    "runlog",
    "0.1.0",
    "Answers about runs.",
    tools = list(
      tool
    )
  )

  expect_s3_class(
    server,
    "mordew_server"
  )
  expect_identical(
    unclass(
      server
    ),
    list(
      server = runlog_server[c(
        "name",
        "version",
        "instructions"
      )],
      registry = list(
        echo = tool
      ),
      resources = list(),
      prompts = list()
    )
  )
  expect_error(
    mcp_server(
      "runlog",
      "0.1.0",
      "Answers about runs.",
      tools = list(
        tool,
        tool
      )
    ),
    "Two tools are named `echo`.",
    fixed = TRUE
  )
})

local_greeter <- function(
  last = c(
    "mordew::mcp_server(",
    "  \"greeter\",",
    "  \"1.0.0\",",
    "  \"Greets people.\",",
    "  tools = list(",
    "    mordew::mcp_tool(",
    "      \"greet\",",
    "      function(name) paste(greeting, name),",
    "      \"Greet\",",
    "      \"Greets someone.\",",
    "      params = c(name = \"Who to greet.\"),",
    "      tags = c(\"@mcpType name type_string()\", \"@mcpReturns text\")",
    "    )",
    "  )",
    ")"
  ),
  env = parent.frame()
) {
  script <- withr::local_tempfile(
    fileext = ".R",
    .local_envir = env
  )
  writeLines(
    c(
      "greeting <- \"Hello\"",
      last
    ),
    script
  )
  script
}

test_that("worker_respond() runs the tools of a script, with what the script defines", {
  script <- local_greeter()

  expect_identical(
    worker_respond(
      json_message(
        '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"greet","arguments":{"name":"Ada"}}}'
      ),
      script,
      runlog_server,
      .libPaths()
    )$result$content[[1]]$text,
    "Hello Ada"
  )
})

test_that("a script served must end with mcp_server()", {
  script <- local_greeter(
    "NULL"
  )

  expect_error(
    served(
      script
    ),
    paste0(
      "`",
      script,
      "` must end with `mcp_server()`."
    ),
    fixed = TRUE
  )
})

test_that("served() sends what a script prints while it loads to stderr, not stdout", {
  script <- local_greeter(
    c(
      "cat(\"Loading the data...\\n\")",
      "print(1:3)",
      eval(
        formals(
          local_greeter
        )$last
      )
    )
  )
  messages <- NULL

  printed <- capture.output(
    messages <- capture.output(
      invisible(
        served(
          script
        )
      ),
      type = "message"
    )
  )

  expect_identical(
    list(
      printed,
      messages
    ),
    list(
      character(),
      c(
        "Loading the data...",
        "[1] 1 2 3"
      )
    )
  )
})

test_that("served() keeps the scripts of two folders apart, under the same relative path", {
  served_name <- function(name) {
    dir <- withr::local_tempdir()
    writeLines(
      paste0(
        "mordew::mcp_server(\"",
        name,
        "\", \"1.0.0\", \"Greets people.\")"
      ),
      file.path(
        dir,
        "server.R"
      )
    )
    withr::with_dir(
      dir,
      served(
        "server.R"
      )$server$name
    )
  }

  expect_identical(
    c(
      served_name(
        "first"
      ),
      served_name(
        "second"
      )
    ),
    c(
      "first",
      "second"
    )
  )
})

test_that("call_tool() calls a tool of a script served over stdio", {
  skip_if_not_installed(
    "processx"
  )
  local_mordew_lib()

  expect_identical(
    call_tool(
      "greet",
      list(
        name = "Ada"
      ),
      package = local_greeter()
    )$content[[1]]$text,
    "Hello Ada"
  )
})

test_that("the expectations take a script, as call_tool() does", {
  skip_if_not_installed(
    "processx"
  )
  local_mordew_lib()
  script <- local_greeter()

  expect_identical(
    tool_definition(
      "greet",
      script
    )$name,
    "greet"
  )
  expect_success(
    expect_hostile_safe(
      "greet",
      list(
        name = "Ada"
      ),
      package = script
    )
  )
})

test_that("mcp_client() talks to an MCP server over stdio, as the client of the user", {
  skip_if_not_installed(
    "processx"
  )
  local_mordew_lib()
  client <- mcp_client(
    rscript(),
    c(
      "--no-init-file",
      "-e",
      paste0(
        ".libPaths(",
        paste(
          deparse(
            .libPaths()
          ),
          collapse = ""
        ),
        "); mordew::run_mcp_server(",
        deparse(
          local_greeter()
        ),
        ")"
      )
    )
  )
  on.exit(
    mcp_close(
      client
    )
  )

  expect_identical(
    list(
      mcp_request(
        client,
        "tools/list"
      )$tools[[1]]$name,
      mcp_request(
        client,
        "tools/call",
        list(
          name = "greet",
          arguments = list(
            name = "Ada"
          )
        )
      )$content[[1]]$text
    ),
    list(
      "greet",
      "Hello Ada"
    )
  )
  expect_error(
    mcp_request(
      client,
      "prompts/get",
      list(
        name = "nope"
      )
    ),
    "Unknown prompt: nope",
    fixed = TRUE
  )
})

test_that("mcp_server() takes the title, the description and the website of the server", {
  expect_identical(
    mcp_server(
      "runlog",
      "0.1.0",
      "Answers about runs.",
      title = "Runlog",
      description = "A running log.",
      website_url = "https://runlog.example"
    )$server,
    list(
      name = "runlog",
      version = "0.1.0",
      title = "Runlog",
      description = "A running log.",
      websiteUrl = "https://runlog.example",
      instructions = "Answers about runs."
    )
  )
})

test_that("mcp_server() keys a resource by its URI, or a template by its URI template", {
  resource <- function(uri) {
    mcp_resource(
      "runs",
      uri,
      function() "Runs",
      "Runs",
      "The runs."
    )
  }
  year <- mcp_resource(
    "runs_of",
    "runlog://runs/{year}",
    function(year) year,
    "Runs of a year",
    "The runs of one year.",
    params = c(
      year = "The year."
    )
  )

  expect_identical(
    names(
      mcp_server(
        "runlog",
        "0.1.0",
        "Answers about runs.",
        resources = list(
          resource(
            "runlog://runs"
          ),
          year
        )
      )$resources
    ),
    c(
      "runlog://runs",
      "runlog://runs/{year}"
    )
  )
})

test_that("mcp_server() stops on a tool whose @mcpApp page is not one of its resources", {
  expect_error(
    mcp_server(
      "runlog",
      "0.1.0",
      "Answers about runs.",
      tools = list(
        mcp_tool(
          "summarise_runs",
          function() "Totals",
          "Year summary",
          "Returns the totals of one year.",
          tags = c(
            "@mcpReturns text",
            "@mcpApp ui://runlog/year-chart"
          )
        )
      )
    ),
    "`summarise_runs`: the page `ui://runlog/year-chart` of `@mcpApp` is not a resource of the server.",
    fixed = TRUE
  )
})

test_that("mcp_server() takes the icons of the server, as @mcpIcon writes them", {
  expect_identical(
    mcp_server(
      "runlog",
      "0.1.0",
      "Answers about runs.",
      icons = "https://runlog.example/icon.png mimeType=image/png"
    )$server$icons,
    list(
      list(
        src = "https://runlog.example/icon.png",
        mimeType = "image/png"
      )
    )
  )
})
