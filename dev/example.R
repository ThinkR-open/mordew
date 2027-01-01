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
  "fastest_runs",
  "runs_between",
  "compare_years",
  "plot_year",
  "show_run",
  "cadence_beat",
  "add_runs",
  "set_goal",
  "delete_run",
  "add_note",
  "plan_run",
  "export_runs",
  "connect_watch",
  "predict_race",
  "show_year",
  "year_data",
  "route_starts"
)) {
  add_tool(
    tool,
    mordew_wd = "inst/runlog"
  )
}
for (resource in c(
  "run_types",
  "goals",
  "months_plot",
  "year_runs"
)) {
  add_resource(
    resource,
    mordew_wd = "inst/runlog"
  )
}
for (prompt in c(
  "review_run",
  "review_year"
)) {
  add_prompt(
    prompt,
    mordew_wd = "inst/runlog"
  )
}
# The text of this prompt is in its function.
unlink(
  "inst/runlog/inst/mordew/prompts/review_year.md"
)
add_app(
  "year_chart",
  mordew_wd = "inst/runlog"
)
add_widget(
  "start_map",
  mordew_wd = "inst/runlog"
)
# What a developer does by hand once the widget uses leaflet.
add_imports(
  "inst/runlog",
  "leaflet"
)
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
