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
