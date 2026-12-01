# Expect a tool to answer extreme arguments

Calls the tool through its MCP server with `args`, replacing one
argument at a time by each extreme value its schema accepts: an empty or
a huge string, the bounds or the largest numbers. Expects an answer,
success or `isError`, to every call: not a server that hangs, nor a tool
that stops the worker running it. A success can still leak data, which
this does not check.

## Usage

``` r
expect_hostile_safe(
  tool,
  args = list(),
  package = testthat::testing_package(),
  timeout = 30
)
```

## Arguments

- tool:

  Name of the tool.

- args:

  Named list of valid arguments, the base of every call. Invalid ones
  fail the expectation: the server would reject every call before the
  tool runs.

- package:

  Package that serves the tool, by default the one being tested.

- timeout:

  Seconds to wait for each answer of the server.
