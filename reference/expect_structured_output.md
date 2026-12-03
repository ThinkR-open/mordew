# Expect a tool to return structured content that matches its output schema

Calls the tool with
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
and checks its `structuredContent` against the output schema that
`@mcpOutput` declares, as the MCP specification asks clients to do.

## Usage

``` r
expect_structured_output(
  tool,
  args = list(),
  package = testthat::testing_package(),
  ...
)
```

## Arguments

- tool:

  Name of the tool.

- args:

  Named list of arguments.

- package:

  Package that serves the tool, by default the one being tested.

- ...:

  Passed to
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md).

## Value

The tool result, invisibly.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the tests of a package made by create_mordew():
expect_structured_output(
  "year_totals",
  list(
    year = 2025
  )
)
} # }
```
