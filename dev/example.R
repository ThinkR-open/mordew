# Rebuilds inst/runlog, the example package: what create_mordew() and the
# add_*() write, then the files of dev/runlog/ on top. Run it after every
# change to R/ or inst/, from the root of {mordew}:
#   Rscript --no-init-file dev/example.R
# Deletes inst/runlog first: edit dev/runlog/, never inst/runlog/. CI fails
# when the committed inst/runlog differs from what this script writes.

pkgload::load_all()

create_mordew(
  "inst/runlog",
  overwrite = TRUE,
  open = FALSE
)
for (tool in c(
  "get_runs",
  "summarise_runs",
  "summarise_runs_by_month",
  "longest_runs",
  "fastest_runs"
)) {
  add_tool(
    tool,
    mordew_wd = "inst/runlog"
  )
}
add_skill(
  "year-review",
  mordew_wd = "inst/runlog"
)
file.copy(
  list.files(
    "dev/runlog",
    full.names = TRUE
  ),
  "inst/runlog",
  recursive = TRUE,
  overwrite = TRUE
)
roxygen2::roxygenise(
  "inst/runlog"
)
