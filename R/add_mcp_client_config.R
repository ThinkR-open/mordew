#' Add the Claude Code configuration file
#'
#' Writes the configuration file of [mcp_client_config()] for Claude Code at
#' the root of the package, as `<package>.json`, and adds it to
#' `.Rbuildignore` and `.gitignore`: it holds the path of the current
#' `Rscript`, which differs from one machine to the next.
#'
#' @inheritParams mcp_client_config
#' @param overwrite Whether to replace an existing file.
#'
#' @return Nothing: called to write the configuration file. A message
#'   gives the file created and the next step.
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' add_mcp_client_config(
#'   path,
#'   overwrite = TRUE
#' )
#' @export
add_mcp_client_config <- function(
  mordew_wd = get_mordew_wd(),
  overwrite = FALSE
) {
  package <- package_name(
    mordew_wd
  )
  file <- file.path(
    mordew_wd,
    paste0(
      package,
      ".json"
    )
  )
  keep_existing(
    file,
    overwrite
  )
  writeLines(
    server_config(
      package
    ),
    file
  )
  add_line(
    file.path(
      mordew_wd,
      ".Rbuildignore"
    ),
    paste0(
      "^",
      gsub(
        ".",
        "\\.",
        basename(
          file
        ),
        fixed = TRUE
      ),
      "$"
    )
  )
  add_line(
    file.path(
      mordew_wd,
      ".gitignore"
    ),
    paste0(
      "/",
      basename(
        file
      )
    )
  )
  say_created(
    file,
    paste(
      "install the package, then start Claude Code with the command that",
      "mordew::mcp_client_config() gives."
    )
  )
}

add_line <- function(
  file,
  line
) {
  lines <- if (file.exists(file)) {
    readLines(
      file,
      warn = FALSE
    )
  }
  if (!line %in% lines) {
    writeLines(
      c(
        lines,
        line
      ),
      file
    )
  }
}
