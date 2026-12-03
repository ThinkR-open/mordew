# Expect a tool to return an error result

Calls the tool with
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
and expects an `isError` result: the error the model reads, not a crash
of the server.

## Usage

``` r
expect_tool_error(tool, args = list(), regexp = NULL, ...)
```

## Arguments

- tool:

  Name of the tool.

- args:

  Named list of arguments.

- regexp:

  Regular expression the error message must match, or `NULL`.

- ...:

  Passed to
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md).

## Value

The tool result, invisibly.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the tests of a package made by create_mordew():
expect_tool_error(
  "longest_runs",
  list(
    n = -1
  ),
  "at least"
)
} # }
```
