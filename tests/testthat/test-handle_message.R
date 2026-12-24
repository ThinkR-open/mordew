summarise_runs_registry <- function(
  returns = "text",
  limit = NULL
) {
  list(
    summarise_runs = list(
      fun = "summarise_runs",
      tool = list(
        name = "summarise_runs",
        description = "Summarise runs by surface.",
        inputSchema = type_object(
          surface = type_string()
        )$schema
      ),
      returns = returns,
      limit = limit
    )
  )
}

test_that("handle_message() answers a ping with an empty result", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "ping"
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = structure(
        list(),
        names = character()
      )
    )
  )
})

test_that("handle_message() answers an unknown method with a JSON-RPC error", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "foo"
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32601,
        message = "Method not found: foo"
      )
    )
  )
})

test_that("handle_message() answers initialize with 2025-11-25 whatever the version asked, or none", {
  version_for <- function(params) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "initialize",
        params = params
      ),
      list(
        name = "runlog",
        version = "0.0.0.9000",
        instructions = "Answers questions about a running log."
      )
    )$result$protocolVersion
  }

  expect_identical(
    c(
      version_for(
        list(
          protocolVersion = "2027-01-01"
        )
      ),
      version_for(
        list()
      )
    ),
    c(
      "2025-11-25",
      "2025-11-25"
    )
  )
})

test_that("handle_message() answers initialize with 2025-11-25 and the server identity", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "initialize",
        params = list(
          protocolVersion = "2025-06-18"
        )
      ),
      list(
        name = "runlog",
        version = "0.0.0.9000",
        instructions = "Answers questions about a running log."
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        protocolVersion = "2025-11-25",
        capabilities = list(
          tools = structure(
            list(),
            names = character()
          ),
          resources = list(
            subscribe = TRUE
          ),
          prompts = structure(
            list(),
            names = character()
          ),
          completions = structure(
            list(),
            names = character()
          ),
          logging = structure(
            list(),
            names = character()
          ),
          tasks = list(
            list = structure(
              list(),
              names = character()
            ),
            cancel = structure(
              list(),
              names = character()
            ),
            requests = list(
              tools = list(
                call = structure(
                  list(),
                  names = character()
                )
              )
            )
          )
        ),
        serverInfo = list(
          name = "runlog",
          version = "0.0.0.9000"
        ),
        instructions = "Answers questions about a running log."
      )
    )
  )
})

test_that("handle_message() lists the tools of the registry as an array", {
  summarise_runs <- list(
    name = "summarise_runs",
    description = "Summarise runs by surface.",
    inputSchema = list(
      type = "object"
    )
  )
  list_runs <- list(
    name = "list_runs",
    description = "List runs of a year.",
    inputSchema = list(
      type = "object"
    )
  )

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/list"
      ),
      entries = list(
        registry = list(
          summarise_runs = list(
            fun = "summarise_runs",
            tool = summarise_runs,
            returns = "text"
          ),
          list_runs = list(
            fun = "list_runs",
            tool = list_runs,
            returns = "table"
          )
        )
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        tools = list(
          summarise_runs,
          list_runs
        )
      )
    )
  )
})

test_that("handle_message() lists no resources when there are none", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/list"
      ),
      entries = list(
        resources = list()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        resources = list()
      )
    )
  )
})

test_that("handle_message() lists the resources as an array", {
  runs <- list(
    uri = "runlog://runs",
    name = "runs",
    description = "Every run of the log.",
    mimeType = "text/markdown"
  )
  surfaces <- list(
    uri = "runlog://surfaces",
    name = "surfaces",
    description = "The surfaces a run can be on.",
    mimeType = "text/plain"
  )

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/list"
      ),
      entries = list(
        resources = list(
          "runlog://runs" = list(
            fun = "runs",
            resource = runs
          ),
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = surfaces
          )
        )
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        resources = list(
          runs,
          surfaces
        )
      )
    )
  )
})

test_that("handle_message() lists the resource templates apart from the resources", {
  surfaces <- list(
    uri = "runlog://surfaces",
    name = "surfaces"
  )
  runs <- list(
    uriTemplate = "runlog://runs/{year}",
    name = "runs"
  )
  resources <- list(
    "runlog://surfaces" = list(
      fun = "surfaces",
      resource = surfaces
    ),
    "runlog://runs/{year}" = list(
      fun = "runs",
      resource = runs
    )
  )
  list_message <- function(
    method
  ) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = method
      ),
      entries = list(
        resources = resources
      )
    )$result
  }

  expect_equal(
    list_message(
      "resources/list"
    ),
    list(
      resources = list(
        surfaces
      )
    )
  )
  expect_equal(
    list_message(
      "resources/templates/list"
    ),
    list(
      resourceTemplates = list(
        runs
      )
    )
  )
})

read_runs <- function(
  uri,
  resources = list(
    "runlog://runs/{year}" = list(
      fun = "runs",
      resource = list(
        uriTemplate = "runlog://runs/{year}",
        name = "runs",
        mimeType = "text/plain"
      ),
      returns = "text"
    )
  )
) {
  runs <- function(year) {
    paste(
      "Runs of",
      year
    )
  }
  latest <- function() {
    "Latest runs"
  }
  handle_message(
    list(
      jsonrpc = "2.0",
      id = 1,
      method = "resources/read",
      params = list(
        uri = uri
      )
    ),
    entries = list(
      envir = environment(),
      resources = resources
    )
  )
}

test_that("handle_message() reads a resource template with the values of its URI", {
  expect_equal(
    read_runs(
      "runlog://runs/2024"
    )$result$contents,
    list(
      list(
        uri = "runlog://runs/2024",
        mimeType = "text/plain",
        text = "Runs of 2024"
      )
    )
  )
})

test_that("handle_message() matches a template variable to one segment of the URI", {
  expect_equal(
    read_runs(
      "runlog://runs/2024/extra"
    )$error,
    list(
      code = -32002,
      message = "Resource not found: runlog://runs/2024/extra",
      data = list(
        uri = "runlog://runs/2024/extra"
      )
    )
  )
})

test_that("handle_message() reads a resource before a template that matches its URI", {
  expect_equal(
    read_runs(
      "runlog://runs/latest",
      list(
        "runlog://runs/{year}" = list(
          fun = "runs",
          resource = list(
            uriTemplate = "runlog://runs/{year}",
            name = "runs",
            mimeType = "text/plain"
          ),
          returns = "text"
        ),
        "runlog://runs/latest" = list(
          fun = "latest",
          resource = list(
            uri = "runlog://runs/latest",
            name = "latest",
            mimeType = "text/plain"
          ),
          returns = "text"
        )
      )
    )$result$contents[[1]]$text,
    "Latest runs"
  )
})

test_that("handle_message() reads the text of a template as any other URI of that template", {
  expect_identical(
    read_runs(
      "runlog://runs/{year}"
    )$result$contents[[1]]$text,
    "Runs of {year}"
  )
})

test_that("handle_message() answers an unknown resource with a JSON-RPC error", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://shoes"
        )
      ),
      entries = list(
        resources = list()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32002,
        message = "Resource not found: runlog://shoes",
        data = list(
          uri = "runlog://shoes"
        )
      )
    )
  )
})

test_that("handle_message() answers a resource read without a uri as invalid params", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          urix = "runlog://surfaces"
        )
      ),
      entries = list(
        resources = list()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32602,
        message = "Invalid params"
      )
    )
  )
})

test_that("handle_message() answers a resource that fails with an internal error", {
  surfaces <- function() {
    stop("No surfaces today.")
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "text/plain"
            ),
            returns = "text"
          )
        )
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32603,
        message = "No surfaces today."
      )
    )
  )
})

test_that("handle_message() answers a resource that does not return text with an internal error", {
  surfaces <- function() {
    data.frame(
      surface = "road"
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "text/plain"
            ),
            returns = "text"
          )
        )
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32603,
        message = "The resource returns text, but returned class data.frame."
      )
    )
  )
})

test_that("handle_message() sends a resource of several lines as one text", {
  surfaces <- function() {
    c(
      "road",
      "trail",
      "track"
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "text/plain"
            ),
            returns = "text"
          )
        )
      )
    )$result$contents[[1]][["text"]],
    "road\ntrail\ntrack"
  )
})

test_that("handle_message() reads a resource and sends its text", {
  surfaces <- function() {
    "road, trail, track"
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "text/plain"
            ),
            returns = "text"
          )
        )
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        contents = list(
          list(
            uri = "runlog://surfaces",
            mimeType = "text/plain",
            text = "road, trail, track"
          )
        )
      )
    )
  )
})

test_that("handle_message() sends the page of an MCP App as HTML text", {
  year_chart <- function() {
    c(
      "<!DOCTYPE html>",
      "<html></html>"
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "ui://runlog/year-chart"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "ui://runlog/year-chart" = list(
            fun = "year_chart",
            resource = list(
              uri = "ui://runlog/year-chart",
              name = "year_chart",
              mimeType = "text/html;profile=mcp-app"
            ),
            returns = "html"
          )
        )
      )
    )$result$contents,
    list(
      list(
        uri = "ui://runlog/year-chart",
        mimeType = "text/html;profile=mcp-app",
        text = "<!DOCTYPE html>\n<html></html>"
      )
    )
  )
})

test_that("handle_message() sends the _meta.ui of a page with its HTML", {
  year_chart <- function() {
    "<!DOCTYPE html>"
  }
  meta <- list(
    ui = list(
      prefersBorder = TRUE
    )
  )

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "ui://runlog/year-chart"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "ui://runlog/year-chart" = list(
            fun = "year_chart",
            resource = list(
              uri = "ui://runlog/year-chart",
              name = "year_chart",
              mimeType = "text/html;profile=mcp-app",
              `_meta` = meta
            ),
            returns = "html"
          )
        )
      )
    )$result$contents,
    list(
      list(
        uri = "ui://runlog/year-chart",
        mimeType = "text/html;profile=mcp-app",
        text = "<!DOCTYPE html>",
        `_meta` = meta
      )
    )
  )
})

test_that("handle_message() sends a table resource as markdown", {
  surfaces <- function() {
    data.frame(
      surface = "road"
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "text/markdown"
            ),
            returns = "table"
          )
        )
      )
    )$result$contents,
    list(
      list(
        uri = "runlog://surfaces",
        mimeType = "text/markdown",
        text = "Rows: 1. Columns: 1.\n\n| surface |\n| --- |\n| road |"
      )
    )
  )
})

test_that("handle_message() sends the rows of a table resource up to its limit", {
  surfaces <- function() {
    data.frame(
      surface = rep(
        "road",
        60
      )
    )
  }

  expect_match(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "text/markdown"
            ),
            returns = "table",
            limit = list(
              rows = 60L
            )
          )
        )
      )
    )$result$contents[[1]]$text,
    "Rows: 60. Columns: 1.",
    fixed = TRUE
  )
})

test_that("handle_message() sends a JSON resource as text", {
  surfaces <- function() {
    list(
      surfaces = c(
        "road",
        "trail"
      )
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://surfaces"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces",
              mimeType = "application/json"
            ),
            returns = "json"
          )
        )
      )
    )$result$contents,
    list(
      list(
        uri = "runlog://surfaces",
        mimeType = "application/json",
        text = '{"surfaces":["road","trail"]}'
      )
    )
  )
})

test_that("handle_message() sends an image resource as a base64 PNG blob", {
  grDevices::pdf(
    NULL
  )
  grDevices::dev.control(
    "enable"
  )
  graphics::plot(
    1:3
  )
  plot <- grDevices::recordPlot()
  grDevices::dev.off()
  elevation <- function() {
    plot
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "resources/read",
        params = list(
          uri = "runlog://elevation"
        )
      ),
      entries = list(
        envir = environment(),
        resources = list(
          "runlog://elevation" = list(
            fun = "elevation",
            resource = list(
              uri = "runlog://elevation",
              name = "elevation",
              mimeType = "image/png"
            ),
            returns = "image"
          )
        )
      )
    )$result$contents,
    list(
      list(
        uri = "runlog://elevation",
        mimeType = "image/png",
        blob = reference_png(
          function() {
            grDevices::replayPlot(
              plot
            )
          }
        )
      )
    )
  )
})

get_review <- function(
  params = list(
    name = "review_run",
    arguments = list(
      run_id = "42"
    )
  ),
  review_run = function(run_id, tone = "kind") {
    paste(
      "Review run",
      run_id,
      "in a",
      tone,
      "tone."
    )
  }
) {
  handle_message(
    list(
      jsonrpc = "2.0",
      id = 1,
      method = "prompts/get",
      params = params
    ),
    entries = list(
      envir = environment(),
      prompts = list(
        review_run = list(
          fun = "review_run",
          prompt = list(
            name = "review_run",
            arguments = list(
              list(
                name = "run_id",
                required = TRUE
              ),
              list(
                name = "tone",
                required = FALSE
              )
            )
          )
        )
      )
    )
  )
}

test_that("handle_message() lists the prompts", {
  review_run <- list(
    name = "review_run",
    arguments = list()
  )

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "prompts/list"
      ),
      entries = list(
        prompts = list(
          review_run = list(
            fun = "review_run",
            prompt = review_run
          )
        )
      )
    )$result,
    list(
      prompts = list(
        review_run
      )
    )
  )
})

test_that("handle_message() gets a prompt as a user message, with its arguments", {
  expect_equal(
    get_review()$result,
    list(
      messages = list(
        list(
          role = "user",
          content = list(
            type = "text",
            text = "Review run 42 in a kind tone."
          )
        )
      )
    )
  )
})

test_that("handle_message() gets a prompt of content blocks as one user message per block", {
  expect_equal(
    get_review(
      review_run = function(run_id) {
        list(
          content_resource(
            "runlog://runs/42",
            text = "Run 42: 10 km."
          ),
          content_text(
            "Review this run."
          )
        )
      }
    )$result,
    list(
      messages = list(
        list(
          role = "user",
          content = list(
            type = "resource",
            resource = list(
              uri = "runlog://runs/42",
              text = "Run 42: 10 km."
            )
          )
        ),
        list(
          role = "user",
          content = list(
            type = "text",
            text = "Review this run."
          )
        )
      )
    )
  )
})

test_that("handle_message() answers an unknown prompt as invalid params", {
  expect_equal(
    get_review(
      list(
        name = "nope"
      )
    )$error,
    list(
      code = -32602,
      message = "Unknown prompt: nope"
    )
  )
})

test_that("handle_message() answers invalid prompt arguments as invalid params", {
  arguments_error <- function(
    arguments
  ) {
    get_review(
      list(
        name = "review_run",
        arguments = arguments
      )
    )$error
  }

  expect_equal(
    arguments_error(
      list()
    ),
    list(
      code = -32602,
      message = "Missing argument `run_id`."
    )
  )
  expect_equal(
    arguments_error(
      list(
        run_id = "42",
        distance = "10"
      )
    ),
    list(
      code = -32602,
      message = "Unknown argument `distance`."
    )
  )
  expect_equal(
    arguments_error(
      list(
        run_id = 42
      )
    ),
    list(
      code = -32602,
      message = "Argument `run_id` must be of type string."
    )
  )
})

test_that("handle_message() answers a prompt get without a name as invalid params", {
  expect_equal(
    get_review(
      list(
        arguments = list()
      )
    )$error,
    list(
      code = -32602,
      message = "Invalid params"
    )
  )
  expect_equal(
    get_review(
      list(
        name = "review_run",
        arguments = list(
          "42"
        )
      )
    )$error,
    list(
      code = -32602,
      message = "Invalid params"
    )
  )
})

test_that("handle_message() answers a prompt that fails or does not return text with an internal error", {
  expect_equal(
    get_review(
      review_run = function(run_id) {
        stop("No runs today.")
      }
    )$error,
    list(
      code = -32603,
      message = "No runs today."
    )
  )
  expect_equal(
    get_review(
      review_run = function(run_id) {
        42
      }
    )$error,
    list(
      code = -32603,
      message = "The prompt returns text or content blocks, but returned class numeric."
    )
  )
})

complete_message <- function(
  params,
  complete_run_ids = function(value, context) {
    paste0(
      value,
      c(
        "1",
        "2"
      )
    )
  }
) {
  handle_message(
    list(
      jsonrpc = "2.0",
      id = 1,
      method = "completion/complete",
      params = params
    ),
    entries = list(
      envir = environment(),
      resources = list(
        "runlog://runs/{year}" = list(
          fun = "runs",
          resource = list(
            uriTemplate = "runlog://runs/{year}"
          ),
          complete = list(
            year = "complete_run_ids"
          )
        )
      ),
      prompts = list(
        review_run = list(
          fun = "review_run",
          prompt = list(
            name = "review_run"
          ),
          complete = list(
            run_id = "complete_run_ids"
          )
        )
      )
    )
  )
}

prompt_completion <- function(
  argument = "run_id"
) {
  list(
    ref = list(
      type = "ref/prompt",
      name = "review_run"
    ),
    argument = list(
      name = argument,
      value = "4"
    )
  )
}

test_that("handle_message() completes a prompt argument with its completion function", {
  expect_equal(
    complete_message(
      prompt_completion()
    )$result,
    list(
      completion = list(
        values = list(
          "41",
          "42"
        ),
        total = 2,
        hasMore = FALSE
      )
    )
  )
})

test_that("handle_message() completes a variable of a resource template", {
  expect_equal(
    complete_message(
      list(
        ref = list(
          type = "ref/resource",
          uri = "runlog://runs/{year}"
        ),
        argument = list(
          name = "year",
          value = "20"
        )
      )
    )$result$completion$values,
    list(
      "201",
      "202"
    )
  )
})

test_that("handle_message() passes the arguments already filled to the completion function", {
  params <- prompt_completion()
  params$context <- list(
    arguments = list(
      year = "2024"
    )
  )

  expect_equal(
    complete_message(
      params,
      function(value, context) {
        paste(
          context$year,
          value
        )
      }
    )$result$completion$values,
    list(
      "2024 4"
    )
  )
  expect_equal(
    complete_message(
      prompt_completion(),
      function(value, context) {
        as.character(
          length(
            context
          )
        )
      }
    )$result$completion$values,
    list(
      "0"
    )
  )
})

test_that("handle_message() answers a completion with an invalid context as invalid params", {
  invalid <- function(
    context
  ) {
    params <- prompt_completion()
    params$context <- context
    complete_message(
      params
    )$error
  }

  expect_equal(
    invalid(
      "2024"
    ),
    list(
      code = -32602,
      message = "Invalid params"
    )
  )
  expect_equal(
    invalid(
      list(
        arguments = list(
          year = 2024
        )
      )
    ),
    list(
      code = -32602,
      message = "Invalid params"
    )
  )
  expect_equal(
    invalid(
      list(
        arguments = list(
          "2024"
        )
      )
    ),
    list(
      code = -32602,
      message = "Invalid params"
    )
  )
})

test_that("handle_message() sends the completion values as an array of strings, without names or NA", {
  completion <- complete_message(
    prompt_completion(),
    function(value, context) {
      c(
        a = "41",
        b = NA,
        c = "42"
      )
    }
  )$result$completion

  expect_identical(
    as.character(
      json_line(
        completion
      )
    ),
    '{"values":["41","42"],"total":2,"hasMore":false}'
  )
})

test_that("handle_message() sends at most 100 completion values, with their total", {
  completion <- complete_message(
    prompt_completion(),
    function(value, context) {
      as.character(
        1:150
      )
    }
  )$result$completion

  expect_length(
    completion$values,
    100
  )
  expect_equal(
    completion[c(
      "total",
      "hasMore"
    )],
    list(
      total = 150,
      hasMore = TRUE
    )
  )
})

test_that("handle_message() sends 100 completion values without saying that there are more", {
  completion <- complete_message(
    prompt_completion(),
    function(value, context) {
      as.character(
        1:100
      )
    }
  )$result$completion

  expect_equal(
    c(
      length(
        completion$values
      ),
      completion[c(
        "total",
        "hasMore"
      )]
    ),
    list(
      100,
      total = 100,
      hasMore = FALSE
    )
  )
})

test_that("handle_message() sends no completion value for an argument without completion function", {
  expect_equal(
    complete_message(
      prompt_completion(
        "tone"
      )
    )$result,
    list(
      completion = list(
        values = list(),
        total = 0,
        hasMore = FALSE
      )
    )
  )
})

test_that("handle_message() answers a completion of an unknown prompt or template as invalid params", {
  expect_equal(
    complete_message(
      list(
        ref = list(
          type = "ref/prompt",
          name = "nope"
        ),
        argument = list(
          name = "run_id",
          value = "4"
        )
      )
    )$error,
    list(
      code = -32602,
      message = "Unknown prompt or resource template."
    )
  )
  expect_equal(
    complete_message(
      list(
        ref = list(
          type = "ref/resource",
          uri = "runlog://surfaces"
        ),
        argument = list(
          name = "year",
          value = "20"
        )
      )
    )$error$code,
    -32602
  )
})

test_that("handle_message() answers a completion without argument as invalid params", {
  expect_equal(
    complete_message(
      list(
        ref = list(
          type = "ref/prompt",
          name = "review_run"
        )
      )
    )$error,
    list(
      code = -32602,
      message = "Invalid params"
    )
  )
})

test_that("handle_message() answers a completion function that fails or does not return text with an internal error", {
  expect_equal(
    complete_message(
      prompt_completion(),
      function(value, context) {
        stop("No runs today.")
      }
    )$error,
    list(
      code = -32603,
      message = "No runs today."
    )
  )
  expect_equal(
    complete_message(
      prompt_completion(),
      function(value, context) {
        42
      }
    )$error,
    list(
      code = -32603,
      message = "The completion returns text, but returned class numeric."
    )
  )
})

test_that("handle_message() sends the structured result of a tool with an output schema", {
  totals <- function() {
    list(
      runs = 12L
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "totals",
          arguments = list()
        )
      ),
      entries = list(
        envir = environment(),
        registry = list(
          totals = list(
            fun = "totals",
            tool = list(
              name = "totals",
              inputSchema = type_object()$schema,
              outputSchema = type_object(
                runs = type_integer()
              )$schema
            ),
            returns = "json"
          )
        )
      )
    )$result$structuredContent,
    list(
      runs = 12L
    )
  )
})

test_that("handle_message() answers a list request with a cursor as invalid params", {
  methods <- c(
    "tools/list",
    "resources/list",
    "resources/templates/list",
    "prompts/list"
  )

  expect_equal(
    lapply(
      methods,
      function(method) {
        handle_message(
          list(
            jsonrpc = "2.0",
            id = 1,
            method = method,
            params = list(
              cursor = "page-2"
            )
          ),
          entries = list(
            registry = list(),
            resources = list(),
            prompts = list()
          )
        )$error
      }
    ),
    rep(
      list(
        list(
          code = -32602,
          message = "Invalid cursor"
        )
      ),
      4
    )
  )
})

call_task_tool <- function(
  params
) {
  totals <- function() {
    "12 runs"
  }
  handle_message(
    list(
      jsonrpc = "2.0",
      id = 1,
      method = "tools/call",
      params = params
    ),
    entries = list(
      envir = environment(),
      registry = list(
        totals = list(
          fun = "totals",
          tool = list(
            name = "totals",
            inputSchema = type_object()$schema,
            execution = list(
              taskSupport = "required"
            )
          ),
          returns = "text"
        )
      )
    )
  )
}

test_that("handle_message() answers a call without task to a tool that requires one as method not found", {
  expect_equal(
    call_task_tool(
      list(
        name = "totals"
      )
    )$error,
    list(
      code = -32601,
      message = "Tool `totals` must run as a task."
    )
  )
})

test_that("handle_message() runs a call with a task itself, as a worker does", {
  expect_equal(
    call_task_tool(
      list(
        name = "totals",
        task = list(
          ttl = 60000
        )
      )
    )$result$content[[1]]$text,
    "12 runs"
  )
})

test_that("handle_message() answers an unknown tool with a JSON-RPC error", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "foo",
          arguments = list()
        )
      ),
      entries = list(
        registry = list()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32602,
        message = "Unknown tool: foo"
      )
    )
  )
})

test_that("handle_message() answers a tool call without a name as invalid params", {
  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          arguments = list()
        )
      ),
      entries = list(
        registry = list()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32602,
        message = "Invalid params"
      )
    )
  )
})

test_that("handle_message() answers a tool call with a non-string name as invalid params", {
  summarise_runs <- function(
    surface
  ) {
    paste0(
      "12 runs on ",
      surface,
      "."
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = 1,
          arguments = list(
            surface = "trail"
          )
        )
      ),
      entries = list(
        registry = summarise_runs_registry(),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32602,
        message = "Invalid params"
      )
    )
  )
})

test_that("handle_message() answers a tool call whose arguments have no names as invalid params", {
  get_runs <- function(
    year = 2025L
  ) {
    paste(
      "Runs of",
      year
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "get_runs",
          arguments = list(
            "not-a-year"
          )
        )
      ),
      entries = list(
        registry = list(
          get_runs = list(
            fun = "get_runs",
            tool = list(
              name = "get_runs",
              description = "List the runs of a year.",
              inputSchema = type_object(
                year = type_integer(
                  required = FALSE
                )
              )$schema
            ),
            returns = "text"
          )
        ),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      error = list(
        code = -32602,
        message = "Invalid params"
      )
    )
  )
})

test_that("handle_message() calls a tool and sends its result", {
  summarise_runs <- function(
    surface
  ) {
    paste0(
      "12 runs on ",
      surface,
      "."
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = list(
            surface = "trail"
          )
        )
      ),
      entries = list(
        registry = summarise_runs_registry(),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "12 runs on trail."
          )
        )
      )
    )
  )
})

test_that("handle_message() calls a tool without arguments", {
  count_runs <- function() {
    "42 runs."
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "count_runs"
        )
      ),
      entries = list(
        registry = list(
          count_runs = list(
            fun = "count_runs",
            tool = list(
              name = "count_runs",
              description = "Count all runs.",
              inputSchema = type_object()$schema
            ),
            returns = "text"
          )
        ),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "42 runs."
          )
        )
      )
    )
  )
})

test_that("handle_message() passes a JSON array to the tool as an R vector", {
  total_distance <- function(
    distances
  ) {
    as.character(
      sum(
        distances
      )
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "total_distance",
          arguments = list(
            distances = list(
              10.5,
              21.1
            )
          )
        )
      ),
      entries = list(
        registry = list(
          total_distance = list(
            fun = "total_distance",
            tool = list(
              name = "total_distance",
              description = "Add up distances.",
              inputSchema = type_object(
                distances = type_array(
                  type_number()
                )
              )$schema
            ),
            returns = "text"
          )
        ),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "31.6"
          )
        )
      )
    )
  )
})

test_that("handle_message() sends a tool error as an isError result", {
  summarise_runs <- function(
    surface
  ) {
    stop(
      "No runs on ",
      surface,
      "."
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = list(
            surface = "beach"
          )
        )
      ),
      entries = list(
        registry = summarise_runs_registry(),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "No runs on beach."
          )
        ),
        isError = TRUE
      )
    )
  )
})

test_that("handle_message() sends invalid arguments as an isError result", {
  summarise_runs <- function(
    surface
  ) {
    paste0(
      "12 runs on ",
      surface,
      "."
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = list(
            surface = 12
          )
        )
      ),
      entries = list(
        registry = summarise_runs_registry(),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "Argument `surface` must be of type string."
          )
        ),
        isError = TRUE
      )
    )
  )
})

test_that("handle_message() sends an error of the validation as an isError result", {
  summarise_runs <- function(
    surface
  ) {
    "12 runs."
  }
  registry <- summarise_runs_registry()
  registry$summarise_runs$tool$inputSchema$properties$surface$pattern <- "("

  response <- suppressWarnings(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = list(
            surface = "road"
          )
        )
      ),
      entries = list(
        registry = registry,
        envir = environment()
      )
    )
  )

  expect_true(
    response$result$isError
  )
  expect_match(
    response$result$content[[1]]$text,
    "invalid regular expression",
    fixed = TRUE
  )
})

test_that("handle_message() sends a serialisation error as an isError result", {
  summarise_runs <- function(
    surface
  ) {
    list(
      surface = surface,
      cache = new.env()
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = list(
            surface = "trail"
          )
        )
      ),
      entries = list(
        registry = summarise_runs_registry(
          returns = "json"
        ),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = "No method asJSON S3 class: environment"
          )
        ),
        isError = TRUE
      )
    )
  )
})

test_that("handle_message() sends a table within the tool row limit", {
  summarise_runs <- function(
    surface
  ) {
    data.frame(
      surface = c(
        "road",
        "trail",
        "track"
      )
    )
  }

  expect_equal(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "summarise_runs",
          arguments = list(
            surface = "trail"
          )
        )
      ),
      entries = list(
        registry = summarise_runs_registry(
          returns = "table",
          limit = list(
            rows = 2
          )
        ),
        envir = environment()
      )
    ),
    list(
      jsonrpc = "2.0",
      id = 1,
      result = list(
        content = list(
          list(
            type = "text",
            text = paste0(
              "Rows: 3 (first 2 shown). Columns: 1.\n\n",
              "| surface |\n",
              "| --- |\n",
              "| road |\n",
              "| trail |"
            )
          )
        )
      )
    )
  )
})

test_that("handle_message() does not answer a notification", {
  expect_null(
    handle_message(
      list(
        jsonrpc = "2.0",
        method = "notifications/initialized"
      )
    )
  )
})

test_that("handle_message() reads the fields of a message by their exact names", {
  summarise_runs <- function(
    surface
  ) {
    paste0(
      "12 runs on ",
      surface,
      "."
    )
  }
  call <- function(
    params
  ) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = params
      ),
      entries = list(
        registry = summarise_runs_registry(),
        envir = environment()
      )
    )
  }

  expect_null(
    handle_message(
      list(
        jsonrpc = "2.0",
        idx = 9,
        method = "ping"
      )
    )
  )
  expect_identical(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        paramsx = list(
          name = "summarise_runs"
        )
      ),
      entries = list(
        registry = summarise_runs_registry()
      )
    )$error$message,
    "Invalid params"
  )
  expect_identical(
    call(
      list(
        namex = "summarise_runs"
      )
    )$error$message,
    "Invalid params"
  )
  expect_true(
    call(
      list(
        name = "summarise_runs",
        argumentsx = list(
          surface = "trail"
        )
      )
    )$result$isError
  )
  expect_true(
    call(
      list(
        name = "summarise_runs",
        argumentsx = list(
          "trail"
        )
      )
    )$result$isError
  )
})

test_that("tools/call passes the values the user gave to the function, with their R types", {
  note_run <- function(
    run_id,
    note,
    laps
  ) {
    paste(
      run_id,
      note,
      class(
        laps
      )
    )
  }

  expect_identical(
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "note_run",
          arguments = list(
            run_id = 12L
          )
        )
      ),
      entries = list(
        registry = list(
          note_run = list(
            fun = "note_run",
            tool = list(
              name = "note_run",
              inputSchema = type_object(
                run_id = type_integer()
              )$schema
            ),
            returns = "text",
            elicit = list(
              message = "Note run {run_id}?",
              requestedSchema = type_object(
                note = type_string(),
                laps = type_integer()
              )$schema
            )
          )
        ),
        envir = environment()
      ),
      elicited = list(
        note = "Tired legs.",
        laps = 4
      )
    )$result$content[[1]]$text,
    "12 Tired legs. integer"
  )
})

url_package_entries <- function() {
  connect <- function() {
    elicit_url(
      "https://example.com/connect?state=abc",
      "Connect your watch to import the runs."
    )
  }
  list(
    envir = environment(),
    registry = list(
      import_runs = list(
        fun = "connect",
        tool = list(
          name = "import_runs",
          inputSchema = type_object()$schema
        ),
        returns = "text"
      )
    ),
    resources = list(
      "runlog://watch" = list(
        fun = "connect",
        resource = list(
          uri = "runlog://watch",
          name = "watch"
        ),
        returns = "text"
      )
    ),
    prompts = list(
      review_watch = list(
        fun = "connect",
        prompt = list(
          name = "review_watch"
        )
      )
    )
  )
}

test_that("a call that needs a web page first answers -32042 with its URL elicitation", {
  local_mocked_bindings(
    page_id = function() "page-abc"
  )
  entries <- url_package_entries()
  required <- list(
    code = -32042,
    message = "This request requires more information.",
    data = list(
      elicitations = list(
        list(
          mode = "url",
          elicitationId = "page-abc",
          url = "https://example.com/connect?state=abc&elicitationId=page-abc",
          message = "Connect your watch to import the runs."
        )
      )
    )
  )
  answer <- function(method, params) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = method,
        params = params
      ),
      entries = list(
        registry = entries$registry,
        envir = entries$envir,
        resources = entries$resources,
        prompts = entries$prompts
      )
    )$error
  }

  expect_equal(
    answer(
      "tools/call",
      list(
        name = "import_runs"
      )
    ),
    required
  )
  expect_equal(
    answer(
      "resources/read",
      list(
        uri = "runlog://watch"
      )
    ),
    required
  )
  expect_equal(
    answer(
      "prompts/get",
      list(
        name = "review_watch"
      )
    ),
    required
  )
})

test_that("a call that asks the client answers input_required with the requests not answered yet", {
  entries <- url_package_entries()
  entries$envir$connect <- function() {
    ask(
      watch = input_form(
        "Which watch?",
        model = type_string()
      )
    )
    "Connected."
  }
  answer <- function(method, params) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = method,
        params = params
      ),
      entries = list(
        registry = entries$registry,
        envir = entries$envir,
        resources = entries$resources,
        prompts = entries$prompts
      )
    )$result
  }
  required <- list(
    resultType = "input_required",
    inputRequests = list(
      watch = unclass(
        input_form(
          "Which watch?",
          model = type_string()
        )
      )
    )
  )

  expect_identical(
    list(
      answer(
        "tools/call",
        list(
          name = "import_runs"
        )
      ),
      answer(
        "resources/read",
        list(
          uri = "runlog://watch"
        )
      ),
      answer(
        "prompts/get",
        list(
          name = "review_watch"
        )
      )
    ),
    list(
      required,
      required,
      required
    )
  )
})

test_that("elicit_url() refuses a URL that carries credentials", {
  expect_error(
    elicit_url(
      "https://ada:s3cret@runlog.example/connect",
      "Connect your account."
    ),
    "`url` must not carry credentials.",
    fixed = TRUE
  )
})

test_that("elicit_url() takes a scheme in capitals, refuses control characters, and cleans its message", {
  local_mocked_bindings(
    page_id = function() "page-abc"
  )
  expect_identical(
    tryCatch(
      elicit_url(
        "HTTPS://RUNLOG.EXAMPLE/connect",
        "Connect\033[31m now."
      ),
      mordew_url_elicitation = function(condition) {
        condition$elicitation
      }
    ),
    list(
      mode = "url",
      elicitationId = "page-abc",
      url = "HTTPS://RUNLOG.EXAMPLE/connect?elicitationId=page-abc",
      message = "Connect now."
    )
  )
  expect_error(
    elicit_url(
      "https://example.com/\a",
      "Connect."
    ),
    "`url` must be an http or https URL.",
    fixed = TRUE
  )
})

test_that("elicit_url() puts the name of the replica in the ID", {
  withr::local_envvar(
    MORDEW_REPLICA = "replica1"
  )

  expect_match(
    tryCatch(
      elicit_url(
        "https://runlog.example/connect",
        "Connect your account."
      ),
      mordew_url_elicitation = function(condition) {
        condition$elicitation$elicitationId
      }
    ),
    "^replica1[.]page-[0-9a-f]{16}$"
  )
})

test_that("elicit_url() takes an http or https URL and a message", {
  expect_error(
    elicit_url(
      "ftp://example.com",
      "Connect."
    ),
    "`url` must be an http or https URL."
  )
  expect_error(
    elicit_url(
      "https://example.com",
      2
    ),
    "`message` must be a string."
  )
})

test_that("elicit_url() gives each call an ID of its own, in the query of the URL, before its fragment", {
  page <- function() {
    tryCatch(
      elicit_url(
        "https://runlog.example/connect#key",
        "Connect your account."
      ),
      mordew_url_elicitation = function(condition) {
        condition$elicitation
      }
    )
  }
  first <- page()
  second <- page()

  expect_match(
    first$elicitationId,
    "^page-[0-9a-f]{16}$"
  )
  expect_false(
    identical(
      first$elicitationId,
      second$elicitationId
    )
  )
  expect_identical(
    first$url,
    paste0(
      "https://runlog.example/connect?elicitationId=",
      first$elicitationId,
      "#key"
    )
  )
})

test_that("handle_message() runs a 2026-07-28 call to a tool that requires a task, since the front made it one", {
  expect_equal(
    call_task_tool(
      list(
        name = "totals",
        `_meta` = list(
          "io.modelcontextprotocol/protocolVersion" = "2026-07-28"
        )
      )
    )$result$content[[1]]$text,
    "12 runs"
  )
})

test_that("handle_message() reads null for an optional argument as absent, and refuses it for a required one", {
  count_runs <- function(
    surface,
    year = 2025L
  ) {
    paste(
      surface,
      year
    )
  }
  call_count <- function(
    arguments
  ) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "count_runs",
          arguments = arguments
        )
      ),
      entries = list(
        registry = list(
          count_runs = list(
            fun = "count_runs",
            tool = list(
              name = "count_runs",
              inputSchema = type_object(
                surface = type_string(),
                year = type_integer(
                  required = FALSE
                )
              )$schema
            ),
            returns = "text"
          )
        ),
        envir = environment()
      )
    )$result
  }

  expect_identical(
    list(
      call_count(
        list(
          surface = "trail",
          year = NULL
        )
      )$content[[1]]$text,
      call_count(
        list(
          surface = NULL
        )
      )$content[[1]]$text
    ),
    list(
      "trail 2025",
      "Argument `surface` must be of type string."
    )
  )
  expect_identical(
    get_review(
      params = list(
        name = "review_run",
        arguments = list(
          run_id = "42",
          tone = NULL
        )
      )
    )$result$messages[[1]]$content$text,
    "Review run 42 in a kind tone."
  )
})
