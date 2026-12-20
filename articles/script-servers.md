# Servers in a script, and the client

## A server in a script

A server can also be an R script rather than a package: it ends with
[`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
which gathers tools, resources and prompts declared with
[`mcp_tool()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
[`mcp_resource()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
and
[`mcp_prompt()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md).
Each takes a name, the function, a title, a description, the
descriptions of the arguments, and the same roxygen tags a package uses,
written as text, so the same checks apply. The script reads these tags
with roxygen2 each time it starts: roxygen2 must be installed where the
server runs, which [mordew](https://github.com/ThinkR-open/mordew) alone
does not do.

``` r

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
`call_tool(package = "server.R")` calls its tools in tests, as do the
`expect_*()` functions given `package = "server.R"`;
[`expect_tool_schema()`](https://thinkr-open.github.io/mordew/reference/expect_tool_schema.md)
and
[`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
source the script in the session of the tests to read its tools. The
front and each worker source the script once, from its folder, so a tool
sees what the script defines before it, such as `runs` above. What the
script prints while it loads, with
[`cat()`](https://rdrr.io/r/base/cat.html) or
[`print()`](https://rdrr.io/r/base/print.html), goes to stderr, out of
the stdio stream.
[`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
also takes the `title`, `description` and `website_url` of the server,
which a package takes from its DESCRIPTION, and its `icons`, which a
package takes from the `@mcpIcon` tags of the roxygen block that
documents `"_PACKAGE"`; clients get them in `serverInfo`.
`mcp_server(skills = "skills")` serves the skills of the folder
`skills/` next to the script, as a package serves those of
`inst/mordew/skills/` (see
[Skills](https://thinkr-open.github.io/mordew/articles/resources-prompts.html#skills)).

## The stdio client

[`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md),
[`mcp_request()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
and
[`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
talk to any MCP server over stdio, written in R or not, as
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
and
[`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
do inside.
[`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
starts the server as a child process and opens a 2025-11-25 session;
[`mcp_request()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
sends a request and returns its result, and an error of the server stops
with its message;
[`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
closes the session and stops the server:

``` r

client <- mordew::mcp_client(
  "Rscript",
  c(
    "--no-init-file",
    "-e",
    "runlog::run_mcp_server()"
  )
)
mordew::mcp_request(
  client,
  "tools/list"
)
mordew::mcp_close(
  client
)
```

`timeout` is the number of seconds to wait for each answer, 90 by
default. The client answers the questions of the server with `answer`,
`sample` and `roots`, as
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
does, and declares only the capabilities it got an answer for.

On Windows, writing a request larger than the pipe buffer to a server
that does not read its stdin blocks until the server reads or exits: the
timeout only applies to the answer.
