local_completion_package <- function(
  env = parent.frame()
) {
  local_dev_package(
    local_tool_package(
      env,
      tools = c(
        "#' Surface",
        "#'",
        "#' One surface a run can be on.",
        "#'",
        "#' @mcpResource runlog://surfaces/{name}",
        "#' @mcpComplete name complete_surfaces",
        "surface <- function(name) {",
        "  name",
        "}",
        "",
        "#' Review a run",
        "#'",
        "#' Asks for a review of one run.",
        "#'",
        "#' @param surface Surface of the run.",
        "#' @param run_id ID of the run.",
        "#' @mcpPrompt",
        "#' @mcpComplete run_id complete_run_ids",
        "review_run <- function(surface, run_id) {",
        "  paste(\"Review run\", run_id)",
        "}",
        "",
        "complete_surfaces <- function(value, context) {",
        "  grep(paste0(\"^\", value), c(\"road\", \"trail\", \"track\"), value = TRUE)",
        "}",
        "",
        "complete_run_ids <- function(value, context) {",
        "  paste0(context$surface, \"-\", value)",
        "}"
      )
    ),
    env
  )
}

test_that("complete_argument() completes a variable of a resource template over stdio", {
  skip_if_not_installed(
    "processx"
  )
  local_completion_package()

  expect_identical(
    complete_argument(
      "runlog://surfaces/{name}",
      "name",
      "tr",
      package = "runlog"
    ),
    c(
      "trail",
      "track"
    )
  )
})

test_that("complete_argument() completes an argument of a prompt with the arguments already filled", {
  skip_if_not_installed(
    "processx"
  )
  local_completion_package()

  expect_identical(
    complete_argument(
      "review_run",
      "run_id",
      "4",
      context = list(
        surface = "trail"
      ),
      package = "runlog"
    ),
    "trail-4"
  )
})

test_that("complete_argument() returns no value for an argument without completion", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_identical(
    complete_argument(
      "review_run",
      "run_id",
      "4",
      package = "runlog"
    ),
    character()
  )
})

test_that("complete_argument() fails on a protocol error", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_error(
    complete_argument(
      "runlog://surfaces/{name}",
      "name",
      "tr",
      package = "runlog"
    ),
    "Unknown prompt or resource template.",
    fixed = TRUE
  )
})
