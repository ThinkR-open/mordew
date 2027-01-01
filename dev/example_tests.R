# Runs the tests of inst/runlog, the example package, against the current
# {mordew}. Run dev/example.R first, then, from the root of {mordew}:
#   Rscript --no-init-file dev/example_tests.R
# Leaves out the tests of the first five tools: they are those that
# add_tool() writes, which fail until the developer fills them.

lib <- tempfile()
dir.create(
  lib
)
.libPaths(
  c(
    lib,
    .libPaths()
  )
)
utils::install.packages(
  ".",
  repos = NULL,
  type = "source",
  lib = lib,
  quiet = TRUE
)
testthat::test_local(
  "inst/runlog",
  filter = "^tool_(get|summarise|longest|fastest)_runs",
  invert = TRUE,
  stop_on_failure = TRUE
)
