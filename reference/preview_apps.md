# Try the MCP Apps in a browser

Serves a development client for the MCP Apps of the package: a web page
that does what a client such as Claude Desktop does with the page of an
MCP App, with no model. It lists the tools that have an `@mcpApp`; you
pick one and write its arguments, and it reads the page from the
development version of the server, shows it in a sandbox, calls the tool
and gives the page its result. It lets the page call the tools of
`@mcpVisibility app`, and shows each message exchanged. The sandbox is
served on the next port, `port + 1`, under the content security policy
that the `@mcpCsp` of the page gives. The HTML of a page that
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
made is read at each call: call the tool again to see a change. Changing
R code, such as a tool or the function of a widget, means restarting
`preview_apps()`.

## Usage

``` r
preview_apps(
  port = 8100,
  mordew_wd = get_mordew_wd(),
  timeout = 90,
  open = interactive()
)
```

## Arguments

- port:

  Port of the development client, on 127.0.0.1. The sandbox takes the
  next one.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

- timeout:

  Seconds to wait for each answer of the server.

- open:

  Whether to open the development client in the browser.

## Value

Nothing: called to serve the development client, until it is
interrupted.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the folder of a package made by create_mordew(), with an MCP App:
preview_apps()
} # }
```
