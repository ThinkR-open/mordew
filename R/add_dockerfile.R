#' Add a Dockerfile
#'
#' Writes a Dockerfile that installs the package with
#' `dockerfiler::dock_from_desc()`, then serves it over HTTP with its worker
#' pool, as a non-root user, on `0.0.0.0`, probed on `/health`. Give it a
#' token, `docker run -e MORDEW_TOKEN=... -p 8080:8080 <image>`, unless a
#' proxy in front authenticates the clients: without one, it warns at
#' start-up. The `.dockerignore` keeps `.Renviron` and `.env` out of the
#' image.
#'
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#' @param port Port the server listens on in the container.
#' @param overwrite Whether to replace an existing file.
#' @param ... Passed to `dockerfiler::dock_from_desc()`.
#'
#' @return Nothing: called to write the `Dockerfile`. A message gives the
#'   file created and the next step.
#' @examples
#' \dontrun{
#' # In the folder of a package made by create_mordew(), with dockerfiler:
#' add_dockerfile()
#' }
#' @export
add_dockerfile <- function(
  mordew_wd = get_mordew_wd(),
  port = 8080,
  overwrite = FALSE,
  ...
) {
  need_package(
    "dockerfiler",
    "add_dockerfile()"
  )
  if (
    utils::packageVersion(
      "dockerfiler"
    ) <
      "1.0.1"
  ) {
    stop(
      "add_dockerfile() needs dockerfiler 1.0.1 or later, whose image ",
      "build fails when a package does not install, and which computes ",
      "the system requirements of a package listed in Remotes. Install it ",
      "with `install.packages(\"dockerfiler\")`."
    )
  }
  package_name(
    mordew_wd
  )
  keep_existing(
    file.path(
      mordew_wd,
      "Dockerfile"
    ),
    overwrite
  )
  dockerfile <- dockerfiler::dock_from_desc(
    file.path(
      mordew_wd,
      "DESCRIPTION"
    ),
    ...
  )
  dockerfile$Dockerfile <- install_from_github(
    dockerfile$Dockerfile
  )
  dockerfile$RUN(
    "useradd --create-home mordew"
  )
  dockerfile$USER(
    "mordew"
  )
  dockerfile$EXPOSE(
    port
  )
  dockerfile$HEALTHCHECK(
    paste0(
      "CMD Rscript -e 'readLines(\"http://127.0.0.1:",
      port,
      "/health\", warn = FALSE)'"
    )
  )
  dockerfile$CMD(
    paste0(
      "[\"Rscript\", \"-e\", \"mordew::run_mcp_server('",
      package_name(
        mordew_wd
      ),
      "', transport = 'http', host = '0.0.0.0', port = ",
      port,
      ")\"]"
    )
  )
  dockerfile$write(
    file.path(
      mordew_wd,
      "Dockerfile"
    )
  )
  add_line(
    file.path(
      mordew_wd,
      ".Rbuildignore"
    ),
    "^Dockerfile$"
  )
  for (secrets in c(".Renviron", ".env")) {
    add_line(
      file.path(
        mordew_wd,
        ".dockerignore"
      ),
      secrets
    )
  }
  say_created(
    file.path(
      mordew_wd,
      "Dockerfile"
    ),
    paste0(
      "build the image with `docker build -t ",
      package_name(
        mordew_wd
      ),
      " ",
      mordew_wd,
      "`, and give its container a MORDEW_TOKEN."
    )
  )
}

install_from_github <- function(
  lines
) {
  sub(
    "remotes::install_version\\(\"mordew\"[^)]*\\)",
    "remotes::install_github(\"ThinkR-open/mordew\")",
    lines
  )
}
