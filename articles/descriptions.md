# Writing tool descriptions

The model picks a tool, and fills its arguments, from text: the
description of each tool, the description of each parameter, and the
instructions of the server. In a
[mordew](https://github.com/ThinkR-open/mordew) package, this text is
the roxygen documentation of the functions. This article shows where
each piece goes, what `runlog` writes in it, and how to measure the
result.

`runlog` is the toy package of this documentation: it answers questions
about a fictional running log, where each run has a date, a type (easy,
long, interval or race), a distance and a duration.

## Where each text goes

| Roxygen | Sent as | Read by |
|----|----|----|
| Title | the tool’s `title` | the user |
| Description | the tool’s `description` | the model |
| `@param` | the `description` of the parameter | the model |
| `@details`, and every paragraph after the description | nothing: R help only | the R user |
| `inst/mordew/instructions.md` | the server’s `instructions` | the model |

The roclet stops on a tool without title, without description, or with a
parameter that has no `@param`. Everything the model needs goes in the
description and the `@param` tags: a third paragraph goes to `@details`,
and the model never reads it.

## What a description says

`runlog` has five tools over the same runs, close on purpose:
`get_runs`, `longest_runs`, `fastest_runs`, `summarise_runs` and
`summarise_runs_by_month`. The documentation of `longest_runs`:

``` r

#' Longest runs
#'
#' Returns the n longest runs, longest first: date (YYYY-MM-DD), type,
#' distance (km) and duration (minutes). Leave the type out to compare all
#' runs. For the fastest runs, use fastest_runs.
#'
#' @param n Number of runs, from 1 to 50.
#' @param type Type of run: "easy", "long", "interval" or "race".
#'
#' @mcpTool
#' @mcpType n type_integer(min = 1, max = 50)
#' @mcpType type type_enum(c("easy", "long", "interval", "race"), required = FALSE)
#' @mcpReturns table
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
```

Its description says, in this order:

- what the tool returns, and in which order: the n longest runs, longest
  first;
- each column, with its unit or its format: date (YYYY-MM-DD), distance
  (km), duration (minutes);
- what an optional parameter left out does: leave the type out to
  compare all runs;
- the neighbour tool, by name, for the question it does not answer: for
  the fastest runs, use `fastest_runs`.

The template that
[`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
writes asks for the same: “What the tool does, when to use it and when
not to, with units and formats.”

Two tools that answer close questions name each other. `summarise_runs`
gives the totals of a year by type of run, and ends with “For month by
month totals, use summarise_runs_by_month.”; `summarise_runs_by_month`
ends with “For totals by type of run, use summarise_runs.”.

Each `@param` gives the unit, the format or the values the parameter
takes, in words: `Four-digit year.`, `Number of runs, from 1 to 50.`,
`Type of run: "easy", "long", "interval" or "race".`. The `@mcpType` tag
writes the same constraints in the schema, which the server enforces.

## The instructions of the server

`inst/mordew/instructions.md` describes the whole server: what it knows
and what it is for. The ones of `runlog`:

    This server answers questions about one runner's training log for 2024
    and 2025: each run has a date, a type (easy, long, interval or race), a
    distance in kilometres and a duration in minutes. Use its tools for any
    question about these runs, and for nothing else.

They give the years the log covers, the four types of run and the units,
once for every tool, and the questions the server does not answer.

## Measuring a description

A description is checked by asking questions, not by reading it. The
evals of
[`use_evals()`](https://thinkr-open.github.io/mordew/reference/use_evals.md)
(see
[Testing](https://thinkr-open.github.io/mordew/articles/testing.md)) ask
each question through a Claude Code session restricted to the package’s
server, and compare the calls of the model with the ones the case
accepts. The cases of `runlog` cover each tool, in French and in
English, and one question that no tool answers:

``` r

cases <- list(
  mordew::eval_case(
    "Quelles sont mes 5 sorties les plus longues ?",
    mordew::tool_call(
      "longest_runs",
      n = 5
    )
  ),
  mordew::eval_case(
    "Mes 3 séances de fractionné les plus rapides.",
    mordew::tool_call(
      "fastest_runs",
      n = 3,
      type = "interval"
    )
  ),
  mordew::eval_case(
    "Quel temps fera-t-il demain à Bruxelles ?"
  )
)
```

Run them again whenever a description, the instructions or the model
changes.

## A description is not a guard

A description tells the model what to do; it does not stop a call. The
model can call a tool against its description, and the content it reads
can steer it (see
[Security](https://thinkr-open.github.io/mordew/articles/security.md)).
What a tool must refuse goes in the types, which the server checks, and
what the user must approve goes in `@mcpConfirm` (see [Writing
tools](https://thinkr-open.github.io/mordew/articles/tools.md)).
