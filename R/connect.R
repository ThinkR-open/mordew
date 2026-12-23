#' Add the Posit Connect file
#'
#' Writes `_server.yml` at the root of the package, with `engine: mordew`,
#' and keeps it out of the build. Posit Connect then serves the package over
#' HTTP through `{mordew}`, following plumber2's `_server.yml` standard:
#' deploy with `rsconnect::deployAPI(".", contentCategory = "mcp")`.
#' Connect authenticates the clients itself, with its API keys.
#'
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#' @param overwrite Whether to replace an existing file.
#'
#' @return Nothing: called to write `_server.yml`. A message gives the file
#'   created and the next step.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_connect(
#'   path
#' )
#' readLines(
#'   file.path(
#'     path,
#'     "_server.yml"
#'   )
#' )
#' @export
add_connect <- function(
  mordew_wd = get_mordew_wd(),
  overwrite = FALSE
) {
  package_name(
    mordew_wd
  )
  settings <- file.path(
    mordew_wd,
    "_server.yml"
  )
  keep_existing(
    settings,
    overwrite
  )
  writeLines(
    "engine: mordew",
    settings
  )
  add_line(
    file.path(
      mordew_wd,
      ".Rbuildignore"
    ),
    "^_server\\.yml$"
  )
  say_created(
    settings,
    paste0(
      "deploy with rsconnect::deployAPI(\"",
      mordew_wd,
      "\", contentCategory = \"mcp\")."
    )
  )
}

launch_server <- function(
  settings,
  host = NULL,
  port = NULL,
  ...
) {
  if (
    !identical(
      trimws(
        readLines(
          settings,
          n = 1,
          warn = FALSE
        )
      ),
      "engine: mordew"
    )
  ) {
    stop(
      settings,
      " must start with `engine: mordew`.",
      call. = FALSE
    )
  }
  path <- dirname(
    settings
  )
  lib <- file.path(
    tempdir(),
    "mordew-connect"
  )
  dir.create(
    lib,
    showWarnings = FALSE
  )
  libs <- .libPaths()
  on.exit(
    .libPaths(
      libs
    )
  )
  .libPaths(
    c(
      lib,
      libs
    )
  )
  tryCatch(
    utils::install.packages(
      path,
      repos = NULL,
      type = "source",
      lib = lib,
      quiet = TRUE
    ),
    warning = function(warning) {
      stop(
        conditionMessage(
          warning
        ),
        call. = FALSE
      )
    }
  )
  run_mcp_server(
    package_name(
      path
    ),
    "http",
    if (is.null(host)) "127.0.0.1" else host,
    if (is.null(port)) 8000 else port,
    token = NULL
  )
}
