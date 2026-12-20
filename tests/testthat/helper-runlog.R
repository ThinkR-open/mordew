local_runlog <- function(
  env = parent.frame()
) {
  path <- file.path(
    withr::local_tempfile(
      .local_envir = env
    ),
    "runlog"
  )
  create_mordew_quietly(
    path
  )
  path
}

server_json <- function() {
  paste0(
    '{\n  "mcpServers": {\n    "runlog": {\n      "command": ',
    jsonlite::toJSON(
      rscript(),
      auto_unbox = TRUE
    ),
    ',\n      "args": ["--no-init-file", "-e", "runlog::run_mcp_server()"]',
    "\n    }\n  }\n}"
  )
}

# what the roclet asks for before it documents a file add_*() wrote
write_texts <- function(
  path
) {
  for (file in list.files(
    file.path(
      path,
      "R"
    ),
    full.names = TRUE
  )) {
    writeLines(
      sub(
        "^#' (Title of|What) the ",
        "#' \\1 this ",
        readLines(
          file
        )
      ),
      file
    )
  }
}
