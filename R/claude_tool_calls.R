claude_tool_calls <- function(
  question,
  mordew_wd = "."
) {
  package <- package_name(
    mordew_wd
  )
  session <- tempfile()
  dir.create(
    session
  )
  on.exit(
    unlink(
      session,
      recursive = TRUE
    )
  )
  write_dev_config(
    mordew_wd,
    file.path(
      session,
      paste0(
        package,
        ".json"
      )
    )
  )
  run <- processx::run(
    "claude",
    c(
      "-p",
      question,
      "--output-format",
      "stream-json",
      "--verbose",
      if (
        nzchar(
          Sys.getenv(
            "ANTHROPIC_API_KEY"
          )
        )
      ) {
        "--bare"
      },
      claude_args(
        package
      )
    ),
    wd = session,
    error_on_status = FALSE
  )
  lines <- strsplit(
    run$stdout,
    "\n"
  )[[1]]
  if (run$status != 0) {
    stop(
      "claude failed: ",
      run$stderr,
      stream_result(
        lines
      ),
      call. = FALSE
    )
  }
  status <- server_status(
    lines,
    package
  )
  if (!identical(status, "connected")) {
    stop(
      "claude did not load the MCP server of `",
      package,
      "`: ",
      if (is.null(status)) {
        "it gave no status for it."
      } else {
        paste0(
          "its status is `",
          status,
          "`."
        )
      },
      call. = FALSE
    )
  }
  failed <- stream_result(
    lines,
    failed = TRUE
  )
  if (length(failed) > 0) {
    stop(
      "claude failed: ",
      failed,
      call. = FALSE
    )
  }
  stream_tool_calls(
    lines,
    package
  )
}
