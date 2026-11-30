test_that("get_prompt() gets a prompt of the package over stdio", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_identical(
    get_prompt(
      "review_run",
      list(
        run_id = "42"
      ),
      package = "runlog"
    ),
    list(
      messages = list(
        list(
          role = "user",
          content = list(
            type = "text",
            text = "Review run 42"
          )
        )
      )
    )
  )
})

test_that("get_prompt() fails on a protocol error", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_error(
    get_prompt(
      "nope",
      package = "runlog"
    ),
    "Unknown prompt: nope",
    fixed = TRUE
  )
})

test_that("get_prompt() answers the requests of ask() with the answer it is given", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package(
    local_tool_package(
      tools = c(
        "#' Review a run",
        "#'",
        "#' Asks the user for the context, then for a review.",
        "#'",
        "#' @mcpPrompt",
        "review_run <- function() {",
        "  answers <- mordew::ask(",
        "    context = mordew::input_form(\"Context?\", context = mordew::type_string())",
        "  )",
        "  paste(\"Review the run in\", answers$context$content$context)",
        "}"
      )
    )
  )

  expect_identical(
    get_prompt(
      "review_run",
      package = "runlog",
      answer = list(
        context = "the rain"
      )
    )$messages[[1]]$content$text,
    "Review the run in the rain"
  )
})
