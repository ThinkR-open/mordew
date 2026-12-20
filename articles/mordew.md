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

# Run during development.

mordew::add_tool(
  name = "name_of_tool"
)

mordew::add_resource(
  name = "name_of_resource"
)

mordew::add_prompt(
  name = "name_of_prompt"
)

mordew::add_app(
  name = "name_of_app"
)

mordew::add_widget(
  name = "name_of_widget"
)

mordew::add_skill(
  name = "name-of-skill"
)

mordew::add_mcp_client_config()

# Fill the evals with questions your users ask, and the calls they should get
usethis::edit_file("dev/evals.R")
```

`dev/03_deploy.R`, before deploying:

``` r

# Run before deploying.

# Check the package
devtools::check()

# Docker: a Dockerfile that serves the package over HTTP
mordew::add_dockerfile()

# Posit Connect: _server.yml makes {mordew} the engine that serves the package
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
    │       ├── test-tool_summarise_runs.R  # unit, schema snapshot, extreme arguments
    │       ├── test-resource_surfaces.R    # unit, read through a client
    │       ├── test-prompt_review_run.R    # unit, got through a client
    │       ├── test-app_year_chart.R       # read through a client
    │       ├── test-widget_plot_totals.R   # unit
    │       ├── test-app_plot_totals_page.R # read through a client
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
  # TODO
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
of the schema of the tool, and extreme arguments (see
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

test_that("summarise_runs answers extreme arguments", {
  skip_on_cran()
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
