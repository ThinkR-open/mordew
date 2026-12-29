# Testing

Testing is at the core of
[mordew](https://github.com/ThinkR-open/mordew). There are three levels,
plus security tests.

| Level | Question answered | Tooling | Where it runs |
|----|----|----|----|
| 1\. Unit | Does the function compute the right result? | testthat | `R CMD check`, CI |
| 2\. Contract | Is the tool exposed correctly over MCP? | [mordew](https://github.com/ThinkR-open/mordew) helpers + testthat snapshots | `R CMD check`, CI |
| 3\. Behaviour | Does the model pick the right tool with the right arguments? | evals through the `claude` CLI | separate CI job, before releases |
| Security | Does the tool resist hostile arguments? | [mordew](https://github.com/ThinkR-open/mordew) helpers | `R CMD check`, CI |

**Level 2, the contract**, is the one nobody covers today. It checks
that:

- every parameter is documented and typed, and every typed parameter
  exists
- the generated JSON schema matches a snapshot, so that any change to a
  tool’s interface shows up in review as a breaking change
- return values serialise to valid MCP content
- errors come back as `isError` results, not as crashes
- a full round-trip works through a real MCP client over stdio

``` r

test_that("summarise_runs is exposed with a stable schema", {
  expect_tool_schema(
    tool = "summarise_runs"
  )
})

test_that("summarise_runs answers through an MCP client", {
  skip_on_cran()
  result <- call_tool(
    tool = "summarise_runs",
    args = list(
      year = 2025
    )
  )
  expect_match(
    result$content[[1]]$text,
    "| easy | 117 |",
    fixed = TRUE
  )
})
```

[`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
writes both tests with the tool: the second one fails until it has the
arguments of the call and the text expected.
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
starts the package’s server in a separate R process and talks to it
through [mordew](https://github.com/ThinkR-open/mordew)’s stdio client,
one server per call so that no state leaks between tests: under
`devtools::test()` the server loads the development version with
[`pkgload::load_all()`](https://pkgload.r-lib.org/reference/load_all.html),
under `R CMD check` it runs the installed package. A protocol error (an
unknown tool) is an R error; a tool error is an `isError` result, which
[`expect_tool_error()`](https://thinkr-open.github.io/mordew/reference/expect_tool_error.md)
checks, with an optional pattern on its message.
[`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md)
reads a resource the same way, through `resources/read`, and returns the
result, a list with `contents`; an unknown URI, or a resource that
fails, is an R error.
[`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md)
reads it and expects its text to match a pattern;
[`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md)
writes that test with the resource, as
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
and
[`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
do with the page of an MCP App.
[`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md)
and
[`expect_prompt()`](https://thinkr-open.github.io/mordew/reference/expect_prompt.md)
do the same for a prompt, through `prompts/get`, and
[`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md)
writes that test with the prompt.
[`complete_argument()`](https://thinkr-open.github.io/mordew/reference/complete_argument.md)
asks for the values of an argument through `completion/complete`: of a
prompt by its name, of a resource template by its URI template, with the
arguments already filled in `context`; it returns them as a character
vector.
[`expect_structured_output()`](https://thinkr-open.github.io/mordew/reference/expect_structured_output.md)
calls a tool and checks its `structuredContent` against its
`@mcpOutput`, as the specification asks clients to.

**Level 3, behaviour**, uses evals: each case is a user prompt with the
tool calls to accept, scored over several runs. Evals need the `claude`
CLI logged in or an API key, cost one request per run and are not
deterministic, so they live in `dev/`, out of `R CMD check`, and run in
a separate CI job started by hand, before releases and whenever a tool
description, the system prompt or the model changes.

``` r

# dev/evals.R of runlog: create_mordew() writes the file, the cases are to write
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
print(
  results
)
write.csv(
  results,
  "dev/evals.csv",
  row.names = FALSE
)
mordew::assert_pass_rate(
  results
)
```

By default,
[`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
asks each question through a Claude Code session restricted to the
package’s server, in its development version, stops when the session did
not load that server, and checks every call the model makes: each
argument on its own terms
([`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md)
accepts part of a name), any of the answers of the case, all the calls
of an answer, and no call for a case without an answer, or for the
answer [`list()`](https://rdrr.io/r/base/list.html), which a case
accepts next to others. A call matches a
[`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md)
when it has its tool and exactly its arguments: an argument the model
adds, even an optional one, makes it another call. The values are
compared as JSON holds them: `"2024"` is not `2024`, an object has the
same keys in any order, and a vector is an array. Each call of an answer
takes one call of the model, so an answer that names the same call twice
needs it twice. Neither the order of the calls nor the calls made
besides those of the answer are compared. It flags a run that takes more
calls than the longest answer. A run whose client fails, as when the API
is overloaded, counts as failed, with the error in place of the calls,
and the other runs go on.
[`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md)
stops when a case passes in less than 80% of its runs: a rate per case,
two cases with the same question included, so that a case that always
fails cannot hide among the others. It gives the runs that passed out of
the runs of each case, and lists the cases with runs that made extra
calls. When `ANTHROPIC_API_KEY` is set, as in the CI workflow, the
session runs with `--bare`, which leaves out the developer’s
`CLAUDE.md`, memory, hooks and plugins: that run is the reference.
Without it, `--bare` would ignore a subscription login, so a local run
on a subscription still reads that configuration. The `claude` CLI
inherits R’s environment: a key in `.Renviron` makes local runs use it,
billed per token, even when the shell has none.

For each question, the results print how many runs did the same thing,
their result and the tools the model called. A run is `passed`,
`passed with extra call(s)` when the model made more calls than the
longest answer of the case, or `failed`: the answers `expected` are then
printed under the calls. The questions with a failed run come last, just
above the total. To see every run, open `dev/evals.csv`: the script
writes there the results of the last evals, failed or not, one row per
run. The workflow `evals.yaml` keeps it as the artifact `evals` of its
run, even when the evals fail.

Claude Code is the default client of
[`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md),
and the only one [mordew](https://github.com/ThinkR-open/mordew) ships.
To measure another model, pass a function as `client`: it takes the
question and the path to the package, asks the model, and returns its
calls, which
[`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
checks in the same way.

``` r

my_client <- function(question, mordew_wd) {
  # Connect the model to the server of the package, ask the question, then
  # return the calls the model made:
  list(
    list(
      tool = "get_runs",
      args = list(
        year = 2024,
        type = "long"
      )
    )
  )
}

mordew::run_evals(
  cases,
  client = my_client
)
```

The client must give the model the tools of the server and no others,
and stop when the server is not connected or when the model failed, as
`claude_tool_calls()` does on a result of the CLI that is an error:
otherwise a case without an answer passes for the wrong reason.

**Security tests** feed hostile arguments to each tool. Wrong types and
values outside the schema never reach it: validation rejects them first,
for every tool. What the schema accepts does reach it, so
[`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md),
which
[`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
writes in the tests of each tool, calls it with valid arguments, then
replaces one at a time by each extreme value its schema accepts: an
empty or a 100,000-character string, one that is not ASCII, holds a line
break, quotes or `../`, the extremes of a date or another format; the
bounds of a number, the largest numbers a message carries when it has
none, 0 and -1. The tool really runs with each of them, side effects
included: test against test data. Its server has no rate limit, so that
every call runs the tool. Every call must get an answer, success or
`isError`: a server that hangs, a tool that runs past the timeout of the
server, or one that stops the worker running it, fails the test. A
success can still leak data, which no generic test can judge: paths
outside the allowed scope are kept out by a `pattern` on the argument
and by OS-level isolation in production.
[`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md),
which the package template runs in a test, reads the code of every
function of the package and flags the calls through which an argument
could become code ([`eval()`](https://rdrr.io/r/base/eval.html),
[`eval.parent()`](https://rdrr.io/r/base/eval.html),
[`parse()`](https://rdrr.io/r/base/parse.html),
[`source()`](https://rdrr.io/r/base/source.html),
[`system()`](https://rdrr.io/r/base/system.html), `shell.exec()` and
similar, [`base::"system"`](https://rdrr.io/r/base/system.html)
included, code under [`quote()`](https://rdrr.io/r/base/substitute.html)
left aside). It only sees direct calls to these functions in the body of
a function: a function passed as a value (`lapply(x, eval)`), a call by
name (`do.call("system", ...)`), a call in a default argument, or
another way to run code
([`pipe()`](https://rdrr.io/r/base/connections.html),
[`glue::glue()`](https://glue.tidyverse.org/reference/glue.html),
[`rlang::eval_tidy()`](https://rlang.r-lib.org/reference/eval_tidy.html),
[`processx::run()`](http://processx.r-lib.org/reference/run.md)) goes
unnoticed, so a clean result is not a proof.

The helpers:
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
[`expect_tool_error()`](https://thinkr-open.github.io/mordew/reference/expect_tool_error.md),
[`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md),
[`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md),
[`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md),
[`expect_prompt()`](https://thinkr-open.github.io/mordew/reference/expect_prompt.md),
[`complete_argument()`](https://thinkr-open.github.io/mordew/reference/complete_argument.md),
[`expect_structured_output()`](https://thinkr-open.github.io/mordew/reference/expect_structured_output.md),
[`expect_tool_schema()`](https://thinkr-open.github.io/mordew/reference/expect_tool_schema.md),
[`eval_case()`](https://thinkr-open.github.io/mordew/reference/eval_case.md),
[`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md),
[`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md),
[`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md),
[`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md),
[`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md),
[`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md),
[`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md).

[`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
serves the package over HTTP and runs scenarios of the official
conformance suite against it, through `npx`: by default the twelve that
need no tool of the suite, such as `server-initialize`, `tools-list` or
`dns-rebinding-protection`. It stops, naming them, on the scenarios that
ran no check, as when `npx` fails without network or a scenario is not
one the suite knows, and does not run on Windows yet. The server and
[mordew](https://github.com/ThinkR-open/mordew)’s client share one
reading of the protocol, so a mistake in it would pass unnoticed between
them: the suite, written by others, catches it.
[`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md),
[`mcp_request()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
and
[`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
talk to any MCP server over stdio, as
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
does inside.

## The official conformance suite

`Rscript dev/conformance.R` builds a test package from
`dev/conformance/`, with the tools, resources and prompts that the
official MCP conformance suite calls, serves it over HTTP, and runs
version 0.2.0-alpha.12 of `npx @modelcontextprotocol/conformance server`
against it; it needs Node, and its arguments go to the suite, such as
`--scenario tools-list`. The suite runs its scenarios at once, so the
server answers up to 100 tool calls and 1000 task requests per second
there, and runs 32 tasks at once. Its 72 checks of 2025-11-25 pass, and
with `--requirements 2026-07-28`, its 194 checks of 2026-07-28, those of
the tasks extension and of the pending scenarios included.
