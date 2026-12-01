# MCP Apps

An MCP App is a web page that the client shows to the user in the
conversation, with the result of a tool: for `runlog`, a chart of the
totals of a year next to the table that `summarise_runs` returns. The
server serves the page; the client shows it, gives it the result of the
tool, and lets it call the tools of the server. The model never sees the
page: it reads the result of the tool, as for any tool, and a client
that does not show pages gets only that result.
[mordew](https://github.com/ThinkR-open/mordew) follows the
`io.modelcontextprotocol/ui` extension, in its stable revision
2026-01-26.

## The page

The page is a resource with a `ui://` URI that returns HTML, with
`@mcpReturns html`:

``` r

#' Year chart
#'
#' A chart of the totals of a year.
#'
#' @mcpResource ui://runlog/year-chart
#' @mcpReturns html
year_chart <- function() {
  readLines(
    system.file(
      "app",
      "year-chart.html",
      package = "runlog"
    )
  )
}
```

The function returns a character vector, sent as one
`text/html;profile=mcp-app` text, one element per line. The roclet stops
on a `ui://` URI without `@mcpReturns html`, or the reverse. The page is
the same at every call of the tool: the data comes from the result of
the tool, which the client passes to the page. The page receives it, and
talks to the client, with the protocol of the extension, in JavaScript:
[mordew](https://github.com/ThinkR-open/mordew) serves the HTML as it
is.

## The tool

A tool names its page with `@mcpApp`:

``` r

#' @mcpTool
#' @mcpApp ui://runlog/year-chart
```

`tools/list` sends the URI in `_meta.ui.resourceUri` of the definition
of the tool, and the client reads the page from it. The roclet, or
[`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
for a server written in a script, stops on a URI that does not start
with `ui://`, and on a page that is not a resource of the server.

## Who may call a tool

`@mcpVisibility` says who may call a tool: `model`, `app`, the page of
an MCP App, or `model app`, both, the default without the tag. A tool
for the page only, such as one that the page calls when the user picks
another year, is not one the model needs:

``` r

#' @mcpTool
#' @mcpVisibility app
```

`tools/list` sends it in `_meta.ui.visibility`, and the client applies
it: it does not show the model a tool without `model`, and refuses a
call of the page to a tool without `app`.

A client that does not know MCP Apps cannot apply it, so the server
checks what the client declared: the `io.modelcontextprotocol/ui`
extension, whose `mimeTypes` hold `text/html;profile=mcp-app`, in the
capabilities of `initialize` or, for 2026-07-28, in the
`clientCapabilities` of each request. A client without it gets no tool
without `model` in `tools/list`; one that calls such a tool by its name
still gets its result. Since the list then depends on the client, a
2026-07-28 `tools/list` of a server with such a tool carries
`cacheScope: "private"`.
