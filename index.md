# `{mordew}`

> Build, test and ship MCP servers as R packages.

**Status: proof of concept**, not yet released. The
[documentation](https://thinkr-open.github.io/mordew/) describes what
the package does today; the [roadmap](#roadmap-and-task-list) lists what
is planned.

## Installation

[mordew](https://github.com/ThinkR-open/mordew) is not on CRAN: install
it from GitHub.

``` r

pak::pak(
  "ThinkR-open/mordew"
)
```

## The idea in one paragraph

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
(fake) running log: dates, types of run, distances and durations.

``` r

# create the package, with its dev/ scripts
mordew::create_mordew(
  path = "runlog"
)

# dev/02_dev.R: creates R/tool_summarise_runs.R and its test file
mordew::add_tool(
  name = "summarise_runs"
)

# dev/02_dev.R: creates R/resource_surfaces.R and its test file
mordew::add_resource(
  name = "surfaces"
)

# try the tools with a model, from the R console
mordew::run_dev(
  chat = ellmer::chat_anthropic()
)

# dev/02_dev.R: creates dev/evals.R and a CI workflow that runs it
mordew::use_evals()

# run the MCP server: stdio by default, transport = "http" for several users
runlog::run_mcp_server()
```

## What `{mordew}` gives

- scaffolding:
  [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md),
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md),
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md),
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md),
  [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md),
  [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md),
  [`use_evals()`](https://thinkr-open.github.io/mordew/reference/use_evals.md),
  `dev/` scripts
- a roclet, an extension of roxygen that runs with
  `devtools::document()`, which turns documentation into a registry of
  tools, resources and prompts
- the MCP specification, revisions 2025-11-25 and 2026-07-28, over stdio
  and HTTP, with a worker pool and limits
- a testing toolkit covering three levels: unit, contract, behaviour,
  plus security
- an SDK API: servers written in a script, and a stdio client
- deployment helpers: Docker and Posit Connect

## Documentation

- [Get
  started](https://thinkr-open.github.io/mordew/articles/mordew.html):
  create a package, add a tool, try it, serve it
- [Writing
  tools](https://thinkr-open.github.io/mordew/articles/tools.html):
  tags, types and return conventions
- [Writing tool
  descriptions](https://thinkr-open.github.io/mordew/articles/descriptions.html):
  the text the model reads to pick a tool, and how to measure it
- [Resources, prompts and
  skills](https://thinkr-open.github.io/mordew/articles/resources-prompts.html)
- [MCP Apps](https://thinkr-open.github.io/mordew/articles/apps.html):
  pages that the client shows with the result of a tool
- [Tasks, progress, logs and
  questions](https://thinkr-open.github.io/mordew/articles/interaction.html)
- [Servers in a script, and the
  client](https://thinkr-open.github.io/mordew/articles/script-servers.html)
- [Connecting
  clients](https://thinkr-open.github.io/mordew/articles/clients.html)
  and [the HTTP
  transport](https://thinkr-open.github.io/mordew/articles/http.html)
- [Testing](https://thinkr-open.github.io/mordew/articles/testing.html),
  [Security](https://thinkr-open.github.io/mordew/articles/security.html)
  and
  [Deployment](https://thinkr-open.github.io/mordew/articles/deployment.html)
- [MCP specification
  coverage](https://thinkr-open.github.io/mordew/articles/protocol.html)
- [Why
  `{mordew}`](https://thinkr-open.github.io/mordew/articles/why.html):
  the design, its prior art and its decisions

## Roadmap and task list

Phases 0 to 5 are built: the proof of concept (tools over stdio and
HTTP, the testing toolkit, deployment to Docker and Posit Connect), then
the coverage of the specification and the SDK API, then MCP Apps and
skills. What is left to publish the proof of concept comes first; what
follows is a direction, not a commitment. The aim is to make
[mordew](https://github.com/ThinkR-open/mordew) an MCP SDK as well as a
framework.

### Publish the proof of concept

Checks rather than code: each needs a real instance.

Run the evals workflow on a real CI job: the `claude` CLI on the runner,
and a missing `ANTHROPIC_API_KEY` secret, are untested

### Before each release

Re-check the client restriction options: they change quickly. Manual for
now (Claude Code flags checked with 2.1.331 on 2026-11-24); automating
it is in the list below

### Later, beyond the proof of concept

The production features below wait until the proof of concept has been
tried by others.

`inst/mordew/config.yml` in the package template: transport, port,
workers, limits, audit log

Worker pool configuration: size, memory, data loaded at start-up

A timeout per tool (`@mcpLimit seconds`), stopping a worker that ignores
the interrupt at its timeout (compiled code), and resource limits

Rows per session on top of rows per call: `@mcpLimit rows` caps one
call, and a model can split its request to get around it

Tasks: a task store shared by replicas, handle checks, and
`expect_task()`

Deployment guide for replicas behind a load balancer ([architecture
A](https://thinkr-open.github.io/mordew/articles/deployment.html)), with
nginx and Kubernetes examples

Load tests: concurrent users, slow tools, timeouts, queue saturation

Check that tools keep no in-memory state (a contract test)

Generated `docker-compose.yml`: MCP server and reverse proxy

Audit log, with queue time and run time

Session-scoped object store, if the prototype shows it is needed

OpenTelemetry spans of the server itself, beyond
[`trace_context()`](https://thinkr-open.github.io/mordew/reference/trace_context.md)

Kubernetes manifests example

Redaction hook and output policies

Automate the restriction check: a separate CI job starts the session
that `mcp_client_config("claude_code")` writes and checks that the model
only gets the server’s tools. It needs the `claude` CLI and an API key
in the repository secrets, and costs a request per run. To verify first:
that the session’s `stream-json` init message lists its tools

Launch the session of `run_dev(client = "claude")` when the R console is
itself a terminal, as in VS Code with vscode-R. To test first:
`system("claude")` from the console, and `isatty(stdin())` to tell it
from Positron, whose console is not a terminal

A ready-made `client` of
[`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
for models other than Claude

Extreme values for arrays and objects in
[`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)

A way to allow a reviewed call in
[`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md),
such as [`system2()`](https://rdrr.io/r/base/system2.html) with fixed
arguments, once a real tool needs one

### Phase 6: documentation and launch

`runlog`, a demo package built with
[mordew](https://github.com/ThinkR-open/mordew) on a fake running log
(distance, elevation gain, pace, surface), in its own repository

Hex sticker

Blog post and conference talk

A stable release on CRAN

Ask the MCP SDK Working Group to list
[mordew](https://github.com/ThinkR-open/mordew) as an official SDK
