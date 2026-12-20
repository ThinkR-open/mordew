# Run eval cases

Asks a model each question and checks its tool calls against the answers
of the case. By default, the model is asked through a Claude Code
session restricted to the package's MCP server, which needs the `claude`
CLI, logged in: each run of a case costs one request. When
`ANTHROPIC_API_KEY` is set, as in CI, the session runs with `--bare`: it
leaves out the developer's `CLAUDE.md`, memory, hooks and plugins, so
that the results do not depend on the machine.

## Usage

``` r
run_evals(
  cases,
  runs = 1,
  mordew_wd = get_mordew_wd(),
  client = claude_tool_calls
)
```

## Arguments

- cases:

  A list of
  [`eval_case()`](https://thinkr-open.github.io/mordew/reference/eval_case.md).

- runs:

  Number of times to ask each case: the model does not always answer the
  same way.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

- client:

  Function that asks a model the question, through Claude Code by
  default. It takes the question and `mordew_wd`, gives the model the
  tools of the package's server only, stops when the server is not
  connected, and returns the calls of the model: a list of lists with
  elements `tool`, the name of the tool, and `args`, the named list of
  its arguments.

## Value

A data frame with one row per run of a case: the number of the `case`,
its `question`, `run`, `passed`, the answers `expected`, the tool
`calls` of the model, their number `n_calls`, and `too_many_calls`,
`TRUE` when the model made more calls than the longest answer of the
case. A run whose client fails is a failed run, its `calls` the error,
and the other runs go on. Printing it groups the identical runs of each
case: how many they are, their result and the tools the model called,
with the answers expected when a run failed. The questions with a failed
run come last.
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) gives the
full table.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the folder of a package made by create_mordew(), with Claude Code:
results <- run_evals(
  list(
    eval_case(
      "Show me my long runs in 2024.",
      tool_call(
        "get_runs",
        year = 2024,
        type = "long"
      )
    )
  ),
  runs = 5
)
assert_pass_rate(
  results
)
} # }
```
