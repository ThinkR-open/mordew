#' Configure an MCP client for the package
#'
#' Writes the most restricted configuration each client allows for the
#' package's MCP server, and says what the restriction leaves out. The server
#' runs with the full path of the current `Rscript`, which a desktop app may
#' not find on its `PATH`.
#'
#' @param client `"claude_code"` for a Claude Code session restricted to the
#'   server, `"claude_desktop"` for Claude Desktop.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#'
#' @return The configuration and its instructions, as lines of text.
#'
#' @examples
#' path <- file.path(
#'   tempfile(),
#'   "runlog"
#' )
#' create_mordew(
#'   path,
#'   open = FALSE
#' )
#' mcp_client_config(
#'   "claude_code",
#'   path
#' )
#' @export
mcp_client_config <- function(
  client = c(
    "claude_code",
    "claude_desktop"
  ),
  mordew_wd = get_mordew_wd()
) {
  client <- match.arg(
    client
  )
  package <- package_name(
    mordew_wd
  )
  json <- server_config(
    package
  )
  structure(
    switch(
      client,
      claude_code = c(
        paste0(
          "Save as ",
          package,
          ".json:"
        ),
        json,
        "",
        "Start a Claude Code session restricted to the server:",
        command_line(
          c(
            "claude",
            claude_args(
              package
            )
          )
        ),
        "",
        paste(
          "The session has no skills, no other MCP servers and no built-in",
          "tools apart from EndConversation, which only ends the conversation.",
          "Claude Code refuses --strict-mcp-config when an organisation",
          "deploys a managed-mcp.json."
        ),
        "",
        paste(
          "--disable-slash-commands also removes /mcp: to see the server's",
          "status, run the command without it."
        )
      ),
      claude_desktop = c(
        "Add to claude_desktop_config.json:",
        json,
        "",
        paste(
          "Claude Desktop keeps its other tools and connectors:",
          "this configuration only adds the server."
        )
      )
    ),
    class = "mordew_client_config"
  )
}

#' @export
print.mordew_client_config <- function(
  x,
  ...
) {
  cat(
    x,
    sep = "\n"
  )
  invisible(
    x
  )
}

claude_args <- function(
  package,
  config = paste0(
    package,
    ".json"
  )
) {
  c(
    "--tools",
    "",
    "--strict-mcp-config",
    "--mcp-config",
    config,
    "--no-chrome",
    "--disallowedTools",
    "mcp__ide",
    "--allowedTools",
    paste0(
      tool_prefix(
        package
      ),
      "*"
    ),
    "--permission-mode",
    "dontAsk",
    "--disable-slash-commands"
  )
}

tool_prefix <- function(
  package
) {
  paste0(
    "mcp__",
    gsub(
      ".",
      "_",
      package,
      fixed = TRUE
    ),
    "__"
  )
}

command_line <- function(
  args
) {
  paste(
    ifelse(
      grepl(
        "^[[:alnum:]_./-]+$",
        args
      ),
      args,
      paste0(
        '"',
        gsub(
          '(["$`]|\\\\(?=["$`\\\\]|$))',
          "\\\\\\1",
          args,
          perl = TRUE
        ),
        '"'
      )
    ),
    collapse = " "
  )
}

server_config <- function(
  package,
  args = c(
    "--no-init-file",
    "-e",
    paste0(
      package,
      "::run_mcp_server()"
    )
  )
) {
  config <- list()
  config[[package]] <- list(
    command = rscript(),
    args = args
  )
  as.character(
    jsonlite::toJSON(
      list(
        mcpServers = config
      ),
      auto_unbox = TRUE,
      pretty = TRUE
    )
  )
}

write_dev_config <- function(
  mordew_wd,
  file
) {
  package <- package_name(
    mordew_wd
  )
  writeLines(
    server_config(
      package,
      server_args(
        package,
        normalizePath(
          mordew_wd
        )
      )
    ),
    file
  )
}

package_name <- function(
  mordew_wd
) {
  description <- file.path(
    mordew_wd,
    "DESCRIPTION"
  )
  if (
    !file.exists(
      description
    )
  ) {
    stop(
      "`",
      mordew_wd,
      "` is not a package: it has no DESCRIPTION.",
      call. = FALSE
    )
  }
  read.dcf(
    description,
    "Package"
  )[[1]]
}
