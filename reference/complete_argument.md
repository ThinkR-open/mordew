# Complete an argument through an MCP client

Starts the package's MCP server in a separate R process and asks it for
the values of an argument over stdio, as an MCP client does while the
user types:
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
for a completion (`@mcpComplete`).

## Usage

``` r
complete_argument(
  ref,
  argument,
  value,
  context = list(),
  package = testthat::testing_package(),
  timeout = 90
)
```

## Arguments

- ref:

  Name of the prompt, or URI template of the resource template.

- argument:

  Name of the argument of the prompt, or of the variable of the
  template.

- value:

  Text typed so far.

- context:

  Named list of the arguments already filled, each a string.

- package:

  Package that serves the tool, by default the one being tested.

- timeout:

  Seconds to wait for each answer of the server: longer by default than
  the 60 seconds a server lets a call run, so that a call too long gets
  the error of the server.

## Value

The values of the completion, a character vector: the first 100.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the tests of a package made by create_mordew():
complete_argument(
  "runlog://surfaces/{name}",
  "name",
  "tr"
)
} # }
```
