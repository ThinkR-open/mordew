# What the tools write goes in a folder of the user, since a package cannot
# write in its own. Not in memory: each worker of the server is an R process.
log_file <- function(
  name
) {
  file.path(
    Sys.getenv(
      "RUNLOG_DIR",
      tools::R_user_dir(
        "runlog"
      )
    ),
    name
  )
}

read_log <- function(
  name,
  default
) {
  file <- log_file(
    name
  )
  if (!file.exists(file)) {
    return(
      default
    )
  }
  utils::read.csv(
    file
  )
}

write_log <- function(
  data,
  name
) {
  file <- log_file(
    name
  )
  dir.create(
    dirname(
      file
    ),
    showWarnings = FALSE,
    recursive = TRUE
  )
  utils::write.csv(
    data,
    file,
    row.names = FALSE
  )
}
