# Get started

[mordew](https://github.com/ThinkR-open/mordew) does for MCP servers
what golem does for Shiny apps: **an MCP server is an R package**. Each
tool is an R function of the package, documented with roxygen and tested
with testthat. [mordew](https://github.com/ThinkR-open/mordew) scaffolds
the package, turns the roxygen documentation into an MCP tool registry,
serves that registry to any MCP client (Claude Code, Claude Desktop,
Codex, Copilot…), and provides the testing, security and deployment
conventions needed to run all this in production.
[mordew](https://github.com/ThinkR-open/mordew) does not ship a chat: a
chat is a separate product, which talks to a
[mordew](https://github.com/ThinkR-open/mordew) server through MCP like
any other client.

The examples use `runlog`, a toy package that answers questions about a
(fake) running log: dates, types of run, distances and durations. It is
built by the steps below, and a copy of it is in the repository of
[mordew](https://github.com/ThinkR-open/mordew), under
[`inst/runlog/`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog).

## Install

[mordew](https://github.com/ThinkR-open/mordew) is not on CRAN: install
it from GitHub.

``` r

pak::pak(
  "ThinkR-open/mordew"
)
```

## Create the package

[`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
creates the package and its `dev/` scripts, and says what it does along
the way:

``` r

mordew::create_mordew(
  path = "runlog"
)
```

It then opens the package: as a project in RStudio, or by moving the
working directory into it elsewhere. `open = FALSE` turns this off. The
rest of this article runs in the folder of the package: the functions
that write or read it take its path in `mordew_wd`, which defaults to
[`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md),
the `mordew.wd` option when it is set and the working directory
otherwise, so `options(mordew.wd = "runlog")` works on it from another
folder.

Its `DESCRIPTION` adds
[`mordew::registry_roclet`](https://thinkr-open.github.io/mordew/reference/registry_roclet.md)
to the roclets of roxygen, its extensions, so that
`devtools::document()` writes the registry of the tools, resources and
prompts in `R/mordew_registry.R`. The `dev/` scripts list the steps of
the project. `dev/01_start.R`, run once, line by line:

``` r

# Run once, at the start of the project, line by line: fill the values first.

# Install the packages used during development
mordew::install_dev_deps()

# Fill the DESCRIPTION
desc::desc_set(
  Title = "What the Server Does (One Line, Title Case)",
  Description = "What the server does (one paragraph).",
  Version = "0.0.0.9000",
  URL = "https://github.com/OWNER/runlog",
  BugReports = "https://github.com/OWNER/runlog/issues"
)
desc::desc_set_authors(
  person(
    "First",
    "Last",
    email = "first.last@example.com",
    role = c("aut", "cre")
  )
)

# Choose a license: see ?usethis::use_mit_license for the others
usethis::use_mit_license("First Last")

# Add a README
usethis::use_readme_md()

# Set up git and its remote
usethis::use_git()
usethis::use_git_remote(
  url = "https://github.com/OWNER/runlog.git"
)

# Go to the next step
usethis::edit_file("dev/02_dev.R")
```

[`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
installs what the `dev/` scripts call: desc, devtools, dockerfiler,
pkgload, roxygen2, rsconnect, testthat and usethis, when one is missing
or older than the version
[mordew](https://github.com/ThinkR-open/mordew) asks for, and says which
ones it installs. The next calls replace the placeholders of the
`DESCRIPTION`, which the first `devtools::check()` needs: the title, the
description, the author and the license.

`dev/02_dev.R`, during development:

``` r

# The calls of the development loop: pick the one you need and change the
# name, do not source the file. Each add_*() stops rather than replace a
# file, and prints the files it created.

## Add something to the server

# A tool: a function that the model calls.
# Creates R/tool_<name>.R and tests/testthat/test-tool_<name>.R.
# To write: the title, the description, the arguments, the body, the tests.
mordew::add_tool(
  name = "name_of_tool"
)

# A resource: content that the client reads at a URI, such as a table.
# Creates R/resource_<name>.R and tests/testthat/test-resource_<name>.R.
# To write: the title, the description, the content, the test.
mordew::add_resource(
  name = "name_of_resource"
)

# A prompt: a message that the user picks in the client.
# Creates R/prompt_<name>.R, inst/mordew/prompts/<name>.md and
# tests/testthat/test-prompt_<name>.R.
# To write: the title, the description, the text in the .md, the test.
mordew::add_prompt(
  name = "name_of_prompt"
)

# An app: an HTML page that the client shows with the result of a tool.
# Creates R/app_<name>.R, inst/app/<name>.html and
# tests/testthat/test-app_<name>.R.
# To write: the title, the description, draw() in the .html, and on the
# tool the tag that the call prints.
mordew::add_app(
  name = "name_of_app"
)

# A widget: the same with an htmlwidget, such as a plotly chart, without
# JavaScript.
# Creates R/widget_<name>.R, R/app_<name>_page.R and their tests, and adds
# htmlwidgets and htmltools to the Imports.
# To write: the function that draws, the title and the description of the
# page, the test, and on the tool the tags that the call prints.
mordew::add_widget(
  name = "name_of_widget"
)

# A skill: instructions that tell the model how to use several tools.
# Creates inst/mordew/skills/<name>/SKILL.md.
# To write: the description and the steps.
mordew::add_skill(
  name = "name-of-skill"
)

## After each change

# Write the registry of the server, R/mordew_registry.R, from the roxygen
# blocks: without it the server keeps the old definitions
devtools::document()

# Run the tests
devtools::test()

## Try it

# Talk to a model that has the tools: gives the command of a Claude Code
# session. With an ellmer chat: run_dev(chat = ellmer::chat_anthropic())
mordew::run_dev(
  client = "claude"
)

# See the apps and the widgets in a browser, without a model
mordew::preview_apps()

# Write runlog.json, the configuration that connects Claude Code to
# the installed package. It holds paths of this machine: git ignores it.
mordew::add_mcp_client_config()

# Fill the evals with questions your users ask, and the calls they should get
usethis::edit_file("dev/evals.R")
```

`dev/03_deploy.R`, before deploying:

``` r

# Run before deploying, line by line: Docker and Posit Connect are two
# alternatives, pick one.

# Check the package
devtools::check()

# Docker: writes a Dockerfile that serves the package over HTTP
mordew::add_dockerfile()

# Posit Connect: writes _server.yml, which makes {mordew} the engine that
# serves the package, then puts the server online
mordew::add_connect()
rsconnect::deployAPI(
  ".",
  contentCategory = "mcp"
)
```

`inst/mordew/instructions.md` holds the instructions that the server
sends to clients, which add them to what the model reads. The ones of
`runlog`:

    This server answers questions about one runner's training log for 2024
    and 2025: each run has a date, a type (easy, long, interval or race), a
    distance in kilometres and a duration in minutes. Use its tools for any
    question about these runs, and for nothing else.

A test of the package fails while this file, a prompt or a skill still
holds the `TODO:` of its template, which the model would read.

## Work with a coding agent

`AGENTS.md`, at the root of the package, is the file that coding agents
read first. It says where things are, which files `devtools::document()`
generates, what to run after a change, and what to ask you before
running: the evals, which send paid requests, and the deployment. It
names the errors an agent meets first, such as the tests that answer
`has no tool named` while `devtools::document()` has not registered the
tool. It points to the `dev/` scripts and to the documentation of
[mordew](https://github.com/ThinkR-open/mordew). `CLAUDE.md` imports it,
for the versions of Claude Code that do not read `AGENTS.md`. Both are
yours: add what is specific to your server.

Each `add_*()`,
[`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
and
[`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
included, prints the files it created and the next step:

    Created:
      ./R/tool_summarise_runs.R
      ./tests/testthat/test-tool_summarise_runs.R
    Next: write the title, the description, the arguments, the body and the tests, then run devtools::document() and devtools::test().

## Anatomy of a package

What
[`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md),
[`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
[`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md),
[`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md),
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md),
[`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md),
[`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md),
[`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md),
[`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
and
[`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md)
generate:

    runlog/
    ├── AGENTS.md                    # what a coding agent needs to work here
    ├── CLAUDE.md                    # imports AGENTS.md, for Claude Code
    ├── DESCRIPTION
    ├── NAMESPACE
    ├── NEWS.md
    ├── R/
    │   ├── tool_summarise_runs.R    # one file per tool
    │   ├── resource_surfaces.R      # one file per resource
    │   ├── prompt_review_run.R      # one file per prompt
    │   ├── app_year_chart.R         # one file per page of an MCP App
    │   ├── widget_plot_totals.R     # one file per widget
    │   ├── app_plot_totals_page.R   # the page that shows the widget
    │   ├── run.R                    # run_mcp_server()
    │   └── mordew_registry.R        # generated by the roclet, do not edit
    ├── inst/
    │   ├── app/
    │   │   └── year_chart.html      # HTML of a page
    │   └── mordew/
    │       ├── instructions.md      # server instructions sent to clients
    │       ├── prompts/
    │       │   └── review_run.md    # text of a prompt
    │       └── skills/
    │           └── year-review/
    │               └── SKILL.md     # a skill: how to use the tools
    ├── tests/
    │   ├── testthat.R
    │   └── testthat/
    │       ├── test-tool_summarise_runs.R  # unit, schema snapshot, called through a client, extreme arguments
    │       ├── test-resource_surfaces.R    # unit, read through a client
    │       ├── test-prompt_review_run.R    # unit, got through a client
    │       ├── test-app_year_chart.R       # read through a client
    │       ├── test-widget_plot_totals.R   # unit
    │       ├── test-app_plot_totals_page.R # read through a client
    │       ├── test-texts.R                # no TODO left in inst/mordew/
    │       └── test-check_tools.R          # no call that can run code
    ├── dev/
    │   ├── 01_start.R
    │   ├── 02_dev.R
    │   ├── 03_deploy.R
    │   └── evals.R                  # behavioural evals, not run by R CMD check
    ├── .github/workflows/evals.yaml # runs dev/evals.R, started by hand, keeps dev/evals.csv
    ├── Dockerfile
    ├── .dockerignore                # keeps .Renviron and .env out of the image
    ├── runlog.json                  # MCP configuration for Claude Code
    └── _server.yml                  # Posit Connect

## Add a tool

`add_tool("summarise_runs")` writes `R/tool_summarise_runs.R`, a
function to fill:

``` r

#' Title of the tool
#'
#' What the tool does, when to use it and when not to, with units and
#' formats.
#'
#' @mcpTool
#' @mcpReturns text
#' @export
summarise_runs <- function() {
  # TODO: give each argument a @param and a @mcpType, such as
  # `@mcpType year type_integer(min = 2024)` (see ?mordew::types), with
  # `required = FALSE` and a default value when it is optional, and return
  # what @mcpReturns says: text, table, image, json or content.
}
```

Once written, its roxygen block describes the tool to the model, and its
tags tell [mordew](https://github.com/ThinkR-open/mordew) the types of
its parameters and what it returns (see [Writing
tools](https://thinkr-open.github.io/mordew/articles/tools.md)):

``` r

#' Year summary
#'
#' Returns the totals of one year for each type of run: number of runs,
#' distance (km) and duration (hours). For month by month totals, use
#' summarise_runs_by_month.
#'
#' @param year Four-digit year.
#'
#' @mcpTool
#' @mcpType year type_integer(min = 2024, max = 2025)
#' @mcpReturns table
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
summarise_runs <- function(
  year
) {
  runs <- get_runs(
    year
  )
  totals(
    runs,
    list(
      type = runs$type
    )
  )
}
```

`get_runs()` is another tool of `runlog`, which gives the runs of a
year, and `totals()` one of its helpers, which adds them up: both are in
the copy of the repository.

[`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
also writes its test file: a test of the function to write, a snapshot
of the schema of the tool, a test of the text the client receives, to
write too, and extreme arguments (see
[Testing](https://thinkr-open.github.io/mordew/articles/testing.md)):

``` r

test_that("summarise_runs works", {
  fail(
    "Write a test for summarise_runs()."
  )
})

test_that("summarise_runs is exposed with a stable schema", {
  mordew::expect_tool_schema(
    "summarise_runs"
  )
})

test_that("summarise_runs answers through an MCP client", {
  skip_on_cran()
  result <- mordew::call_tool(
    "summarise_runs",
    list()
  )
  expect_match(
    result$content[[1]]$text,
    "Write the text expected from summarise_runs().",
    fixed = TRUE
  )
})

test_that("summarise_runs answers extreme arguments", {
  skip_on_cran()
  # with the arguments of a valid call, such as list(year = 2025)
  mordew::expect_hostile_safe(
    "summarise_runs",
    list()
  )
})
```

`devtools::document()` then writes the tool in the registry. The package
also holds a test that no function can turn an argument into code:

``` r

test_that("no function can turn an argument into code", {
  expect_identical(
    mordew::check_tools(),
    character()
  )
})
```

## Try it

[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
starts the server of the package in a separate R process, calls the tool
through MCP and returns its result:

``` r

devtools::load_all()
mordew::call_tool(
  "summarise_runs",
  list(
    year = 2025
  ),
  package = "runlog"
)
```

[`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
connects a model to the tools of the package under development, through
ellmer or Claude Code (see [Development
loop](https://thinkr-open.github.io/mordew/articles/clients.html#development-loop-run_dev)):

``` r

mordew::run_dev(
  chat = ellmer::chat_anthropic()
)
```

## Serve it

[`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md),
which
[`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
writes in `R/run.R`, serves the package: over stdio by default, to the
client that started the R process, or over HTTP with
`transport = "http"`. Once the package is installed, Claude Code starts
it with:

``` bash
claude mcp add runlog -- Rscript --no-init-file -e "runlog::run_mcp_server()"
```

[Connecting
clients](https://thinkr-open.github.io/mordew/articles/clients.md) gives
the configuration of Claude Desktop and of the other clients, and [the
HTTP transport](https://thinkr-open.github.io/mordew/articles/http.md)
how several users share one server.

## Where to go next

- [Writing
  tools](https://thinkr-open.github.io/mordew/articles/tools.md): tags,
  types and return conventions
- [Resources, prompts and
  skills](https://thinkr-open.github.io/mordew/articles/resources-prompts.md)
- [MCP Apps](https://thinkr-open.github.io/mordew/articles/apps.md):
  pages that the client shows with the result of a tool
- [Tasks, progress, logs and
  questions](https://thinkr-open.github.io/mordew/articles/interaction.md)
- [Servers in a script, and the
  client](https://thinkr-open.github.io/mordew/articles/script-servers.md)
- [Connecting
  clients](https://thinkr-open.github.io/mordew/articles/clients.md) and
  [the HTTP
  transport](https://thinkr-open.github.io/mordew/articles/http.md)
- [Testing](https://thinkr-open.github.io/mordew/articles/testing.md),
  [Security](https://thinkr-open.github.io/mordew/articles/security.md)
  and
  [Deployment](https://thinkr-open.github.io/mordew/articles/deployment.md)
- [MCP specification
  coverage](https://thinkr-open.github.io/mordew/articles/protocol.md)
- [Why
  `{mordew}`](https://thinkr-open.github.io/mordew/articles/why.md): the
  design, its prior art and its decisions

## Find an example

`runlog` has an example of what a server can do, one file each, with its
test in `tests/testthat/`:

| Feature | File |
|----|----|
| A tool that returns a table | [`tool_get_runs.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_get_runs.R) |
| Structured output and an icon (`@mcpOutput`, `@mcpIcon`) | [`tool_compare_years.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_compare_years.R) |
| An image, a boolean argument, `@mcpHeader` | [`tool_plot_year.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_plot_year.R) |
| Text, image, resource and link in one result (`content_*()`) | [`tool_show_run.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_show_run.R) |
| A sound, and a tool name that is not the name of the function | [`tool_cadence_beat.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_cadence_beat.R) |
| Dates, `@mcpSchema`, `@mcpLimit rows` | [`tool_runs_between.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_runs_between.R) |
| An array of objects, and a tool that writes | [`tool_add_runs.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_add_runs.R) |
| `@mcpIdempotent`, and [`notify_resource_updated()`](https://thinkr-open.github.io/mordew/reference/notify_resource_updated.md) | [`tool_set_goal.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_set_goal.R) |
| A confirmation, with a field for the user (`@mcpConfirm`, `@mcpElicit`) | [`tool_delete_run.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_delete_run.R) |
| A text written by the model of the client (`@mcpSample`) | [`tool_add_note.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_add_note.R) |
| [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md): a form, then a text of the model | [`tool_plan_run.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_plan_run.R) |
| [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md): the folders of the client | [`tool_export_runs.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_export_runs.R) |
| A web page to sign in ([`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)) | [`tool_connect_watch.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_connect_watch.R) |
| A task, its progress, its logs and the trace of the client | [`tool_predict_race.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_predict_race.R) |
| A resource as text | [`resource_run_types.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/resource_run_types.R) |
| A resource as JSON | [`resource_goals.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/resource_goals.R) |
| A resource as an image | [`resource_months_plot.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/resource_months_plot.R) |
| A resource template, with completion | [`resource_year_runs.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/resource_year_runs.R) |
| A prompt whose completion depends on another argument | [`prompt_review_run.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/prompt_review_run.R) |
| A prompt with an image | [`prompt_review_year.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/prompt_review_year.R) |
| The page of an MCP App | [`app_year_chart.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/app_year_chart.R) |
| A tool that only the page calls (`@mcpVisibility`) | [`tool_year_data.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/tool_year_data.R) |
| A widget, and a page that loads from outside (`@mcpWidget`, `@mcpCsp`) | [`widget_start_map.R`](https://github.com/ThinkR-open/mordew/tree/main/inst/runlog/R/widget_start_map.R) |

The tools that write keep their files in a folder of the user,
`tools::R_user_dir("runlog")`, or in `RUNLOG_DIR`: each worker of the
server is an R process of its own, so a tool keeps nothing in memory.
`connect_watch` sends to a page that does not exist.
