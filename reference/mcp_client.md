# Talk to an MCP server over stdio

`mcp_client()` starts an MCP server as a child process, as a client
application does, and opens an MCP 2025-11-25 session with it over
stdio. `mcp_request()` sends it a request and returns the result;
`mcp_close()` closes the session and stops the server. The server can be
written in any language. The client answers the questions of the server
with `answer`, `sample` and `roots`, as
[`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
does, and declares only the capabilities it got an answer for.

## Usage

``` r
mcp_client(
  command,
  args = character(),
  timeout = 30,
  answer = NULL,
  sample = NULL,
  roots = NULL
)

mcp_request(client, method, params = NULL)

mcp_close(client)
```

## Arguments

- command:

  The command that starts the server.

- args:

  Its arguments.

- timeout:

  Seconds to wait for each answer of the server.

- answer:

  What the user answers when the tool asks before it runs
  (`@mcpConfirm`, `@mcpElicit`), with the `"mordew"` client: a named
  list of the fields of the form, accepted,
  [`list()`](https://rdrr.io/r/base/list.html) to accept a confirmation,
  or `"decline"` or `"cancel"`, also the answer to every form of
  [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md).
  `NULL` calls as a client that cannot ask the user.

- sample:

  The text the model of the client writes when the tool asks for one
  (`@mcpSample`,
  [`input_sample()`](https://thinkr-open.github.io/mordew/reference/ask.md)),
  with the `"mordew"` client. `NULL` calls as a client that cannot
  sample.

- roots:

  The URIs of the roots of the client, a character vector, when the tool
  asks for them
  ([`input_roots()`](https://thinkr-open.github.io/mordew/reference/ask.md)),
  with the `"mordew"` client. `NULL` calls as a client without roots.

- client:

  A client made by `mcp_client()`.

- method:

  The method of the request, such as `"tools/call"`.

- params:

  The parameters of the request, a named list.

## Value

`mcp_client()`: the client. `mcp_request()`: the result of the request,
a list; an error of the server stops with its message. `mcp_close()`:
`NULL`, invisibly.
