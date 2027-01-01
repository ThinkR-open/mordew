# The tools that write keep their files in RUNLOG_DIR: a new folder for each
# test, never the log of the user. In a setup file, not a helper one:
# load_all() also runs the helpers in the workers of the server.
new_log <- function() {
  Sys.setenv(
    RUNLOG_DIR = tempfile(
      "runlog"
    )
  )
}
new_log()
