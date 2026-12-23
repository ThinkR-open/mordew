# Does {mordew} follow the MCP specification? Builds a package from
# dev/conformance/, serves it on port 18770 and runs the official
# conformance suite against it. From the root of {mordew}:
#   Rscript --no-init-file dev/conformance.R                             # 2025-11-25
#   Rscript --no-init-file dev/conformance.R --requirements 2026-07-28
# The arguments go to the suite: --scenario tools-list runs one scenario.
# Needs Node and the network, for npx. Writes in the temporary folder only,
# and exits with the status of the suite.

pkgload::load_all()

package <- file.path(
  tempdir(),
  "conformance"
)
create_mordew(
  package,
  overwrite = TRUE,
  open = FALSE
)
file.copy(
  list.files(
    "dev/conformance",
    full.names = TRUE
  ),
  package,
  recursive = TRUE,
  overwrite = TRUE
)
roxygen2::roxygenise(
  package
)
lib <- tempfile()
dir.create(
  lib
)
utils::install.packages(
  c(
    ".",
    package
  ),
  lib,
  repos = NULL,
  type = "source",
  quiet = TRUE
)

port <- 18770
server <- processx::process$new(
  file.path(
    R.home(
      "bin"
    ),
    "Rscript"
  ),
  c(
    "--no-init-file",
    "-e",
    sprintf(
      '.libPaths(c("%s", .libPaths())); mordew::run_mcp_server("conformance", transport = "http", port = %d, token = NULL, tool_calls = 100, tasks = 32, task_requests = 1000)',
      lib,
      port
    )
  ),
  stdout = "|",
  stderr = "2>&1"
)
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
    ) ||
      !server$is_alive()
  ) {
    break
  }
}
status <- system2(
  "npx",
  c(
    "-y",
    "@modelcontextprotocol/conformance@0.2.0-alpha.12",
    "server",
    "--url",
    paste0(
      "http://127.0.0.1:",
      port,
      "/mcp"
    ),
    commandArgs(
      TRUE
    )
  )
)
server$kill()
quit(
  status = status
)
