#' Expect a package to pass the official MCP conformance suite
#'
#' Serves the package over HTTP in a separate R process and runs scenarios
#' of the official MCP conformance suite against it, through `npx`, which
#' needs Node.js. The default scenarios need no tool of the package; the
#' others call tools, resources and prompts with the names of the suite.
#' It stops, naming them, on the scenarios that ran no check: `npx` failed,
#' or the suite does not know them. Not supported on Windows yet.
#'
#' @param scenarios The scenarios to run, as `npx
#'   @modelcontextprotocol/conformance list --server` names them.
#' @param version The version of the suite.
#' @param timeout Seconds to wait for the server to start.
#' @inheritParams call_tool
#'
#' @return The checks of the suite, invisibly.
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew(), with Node.js:
#' expect_conformance()
#' }
#' @export
expect_conformance <- function(
  scenarios = c(
    "server-initialize",
    "server-session-lifecycle",
    "ping",
    "logging-set-level",
    "tools-list",
    "resources-list",
    "prompts-list",
    "dns-rebinding-protection",
    "server-sse-multiple-streams",
    "caching",
    "http-header-validation",
    "sep-2164-resource-not-found"
  ),
  package = testthat::testing_package(),
  version = "0.2.0-alpha.12",
  timeout = 60
) {
  if (on_windows()) {
    stop(
      "The conformance suite is not supported on Windows yet.",
      call. = FALSE
    )
  }
  if (!nzchar(Sys.which("npx"))) {
    stop(
      "expect_conformance() needs `npx`, from Node.js.",
      call. = FALSE
    )
  }
  port <- free_port()
  server <- processx::process$new(
    rscript(),
    server_args(
      package,
      find.package(
        package
      ),
      paste0(
        "transport = \"http\", port = ",
        port,
        ", token = NULL, tool_calls = 100, task_requests = 1000"
      )
    ),
    stdout = "|",
    stderr = "2>&1"
  )
  on.exit(
    server$kill()
  )
  started <- Sys.time()
  repeat {
    server$poll_io(
      1000
    )
    if (
      any(
        grepl(
          "Serving at",
          server$read_output_lines()
        )
      )
    ) {
      break
    }
    if (
      !server$is_alive() ||
        difftime(Sys.time(), started, units = "secs") > timeout
    ) {
      stop(
        "The server of `",
        package,
        "` did not start.",
        call. = FALSE
      )
    }
  }
  results <- tempfile()
  for (scenario in scenarios) {
    processx::run(
      "npx",
      c(
        "-y",
        paste0(
          "@modelcontextprotocol/conformance@",
          version
        ),
        "server",
        "--url",
        paste0(
          "http://127.0.0.1:",
          port,
          "/mcp"
        ),
        "--scenario",
        scenario,
        "-o",
        file.path(
          results,
          scenario
        )
      ),
      error_on_status = FALSE
    )
  }
  checks <- lapply(
    file.path(
      results,
      scenarios
    ),
    read_checks
  )
  silent <- scenarios[lengths(checks) == 0]
  if (length(silent) > 0) {
    stop(
      "The conformance suite ran no check for these scenarios, which `npx` ",
      "failed to run or the suite does not know: ",
      paste0(
        "`",
        silent,
        "`",
        collapse = ", "
      ),
      ".",
      call. = FALSE
    )
  }
  checks <- unlist(
    checks,
    recursive = FALSE
  )
  failed <- Filter(
    function(check) {
      identical(check$status, "FAILURE")
    },
    checks
  )
  testthat::expect(
    length(failed) == 0,
    paste0(
      "The server fails ",
      length(failed),
      " conformance check",
      if (length(failed) > 1) "s",
      ":\n",
      paste0(
        vapply(failed, `[[`, "", "id"),
        ": ",
        vapply(
          failed,
          function(check) paste(check$errorMessage, collapse = " "),
          ""
        ),
        collapse = "\n"
      )
    )
  )
  invisible(
    checks
  )
}

read_checks <- function(
  folder
) {
  unlist(
    lapply(
      list.files(
        folder,
        "checks[.]json$",
        recursive = TRUE,
        full.names = TRUE
      ),
      jsonlite::fromJSON,
      simplifyVector = FALSE
    ),
    recursive = FALSE
  )
}

free_port <- function() {
  socket <- nanonext::socket(
    listen = "tcp://127.0.0.1:0"
  )
  on.exit(
    close(
      socket
    )
  )
  nanonext::opt(
    socket$listener[[1]],
    "tcp-bound-port"
  )
}
