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
2026-01-26: [its
specification](https://github.com/modelcontextprotocol/ext-apps/blob/main/specification/2026-01-26/apps.mdx)
says what a page sends and receives.

## The page

`add_app("year_chart")` creates the page in `inst/app/year_chart.html`,
the resource that serves it in `R/app_year_chart.R`, and the test that
reads it through a client, which fails while the `TODO` of `draw()` is
in the page. It also gives the tag to paste on the tool,
`@mcpApp ui://runlog/year_chart`. To draw an htmlwidget without writing
JavaScript, see [Widgets](#widgets).

The resource has a `ui://` URI and returns HTML, with
`@mcpReturns html`:

``` r

#' Year chart
#'
#' A chart of the totals of a year.
#'
#' @mcpResource ui://runlog/year_chart
#' @mcpReturns html
#' @export
year_chart <- function() {
  readLines(
    system.file(
      "app",
      "year_chart.html",
      package = "runlog"
    )
  )
}
```

The page that
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
writes already talks to the client, with the protocol of the extension,
in JavaScript: it opens the exchange with `ui/initialize`, sends its
size and answers the requests of the client. It shows the result of the
tool as text; its `draw()` function, which receives that result, is the
one to write. It also shows a line while the tool runs
(`ui/notifications/tool-input`), the text of a result in error, and the
reason of a cancel (`ui/notifications/tool-cancelled`); it follows the
theme and the style variables the client gives at `ui/initialize` and in
`ui/notifications/host-context-changed`. Its `callTool(name, args)`
calls a tool of the server with `tools/call`, one the page may call (see
`@mcpVisibility` below), and gives a promise of its result:
`callTool("get_runs", {year: 2025}).then(draw)`. In the `runlog` example
that [mordew](https://github.com/ThinkR-open/mordew) ships, the page of
`show_year` does so when the user picks another year.

The function returns a character vector, sent as one
`text/html;profile=mcp-app` text, one element per line. The roclet stops
on a `ui://` URI without `@mcpReturns html`, or the reverse. The page is
the same at every call of the tool: the data comes from the result of
the tool, which the client passes to the page.
[mordew](https://github.com/ThinkR-open/mordew) serves the HTML as it
is.

## What the page may do

The client shows the page in a sandbox that, by default, loads nothing
from outside: no script, image, font or call to another server. Tags of
the page loosen it, and set how the client shows it:

| Tag | `_meta.ui` field | What it gives the page |
|----|----|----|
| `@mcpCsp connect <domain>...` | `csp.connectDomains` | Servers the page may call, such as an API |
| `@mcpCsp resource <domain>...` | `csp.resourceDomains` | Where the page may load scripts, images, styles and fonts from |
| `@mcpCsp frame <domain>...` | `csp.frameDomains` | Pages the page may embed in a frame |
| `@mcpCsp baseUri <domain>...` | `csp.baseUriDomains` | Base URIs the page may set |
| `@mcpPermission <permission>...` | `permissions` | `camera`, `microphone`, `geolocation` and `clipboardWrite`, which the client may grant |
| `@mcpDomain <domain>` | `domain` | A dedicated origin for the page, in the format each client documents |
| `@mcpBorder <true\|false>` | `prefersBorder` | Whether the client draws a border around the page; without the tag, the client decides |

`@mcpCsp` takes one kind then one domain or more, and repeats for more
kinds or more domains:

``` r

#' @mcpResource ui://runlog/year_chart
#' @mcpReturns html
#' @mcpCsp resource https://cdn.jsdelivr.net
#' @mcpPermission geolocation
#' @mcpDomain runlog-year-chart.example.com
#' @mcpBorder false
```

The server sends `_meta.ui` with the page, in `resources/list` and in
the content of `resources/read`. The roclet stops on a domain that is
not an origin, such as `*` alone, on an unknown kind, permission or
border, and on these tags for a resource that is not a page. A page that
embeds its scripts and styles needs no `@mcpCsp`.

## The tool

A tool names its page with `@mcpApp`:

``` r

#' @mcpTool
#' @mcpApp ui://runlog/year_chart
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

## Widgets

`add_widget("plot_totals")` creates the function that draws the widget
in `R/widget_plot_totals.R`, the page that shows it in
`R/app_plot_totals_page.R`, and their tests, and adds htmlwidgets and
htmltools to the `Imports` of the package. It gives the two tags to
paste on the tool, `@mcpApp ui://runlog/plot_totals_page` and
`@mcpWidget plot_totals`.

`@mcpWidget plot_totals` names a function of the package that takes the
value of the tool and returns an htmlwidget, such as a plotly chart or a
leaflet map, drawn from that value; the tool needs `@mcpApp`. The model
still gets the value of the tool, converted as `@mcpReturns` says, and
the result carries the widget in `_meta["mordew/widget"]`, which the
client passes to the page and the specification keeps out of the context
of the model. A client that did not declare the extension gets the value
alone, and so does any client when the widget function fails: the server
then sends the client an `error` log that names the widget. For example:

``` r

#' @mcpTool
#' @mcpReturns table
#' @mcpApp ui://runlog/plot_totals_page
#' @mcpWidget plot_totals
```

`_meta["mordew/widget"]` holds the HTML of the widget in `html`, and its
dependencies in `dependencies`, each with its `name`, its `version`, its
`scripts` and its `styles` as text: the files that the styles use, such
as images and fonts, become `data:` URIs, and a style that another one
imports is written in its place, so that the page loads nothing from
outside. A font embedded this way may still be blocked: the default
content security policy of the MCP Apps specification of 2026-01-26 has
no `font-src` that allows `data:`, and a browser given that policy
blocks the font; this was not checked in a real host, and
`@mcpCsp resource` takes origins only. A widget whose icons are a font
may then lose them. A file that a style names and that is not there
stays as it is written, and the server sends a `warning` log that names
it. A plotly chart carries about 3.7 MB of scripts, a leaflet map about
450 KB. A dependency that names a URL in place of local files is
refused, since nothing of it could be sent, and so is one with `head`,
`meta`, an `attachment` or a script of a `type` such as `module`, which
the page cannot take; plotly, leaflet and DT have none. A widget
function that fails, or that returns `NULL`, leaves the result of the
tool without its widget.

[`widget_page()`](https://thinkr-open.github.io/mordew/reference/widget_page.md)
gives the page that draws it, the same for every widget:

``` r

#' Year chart
#'
#' A chart of the totals of a year.
#'
#' @mcpResource ui://runlog/plot_totals_page
#' @mcpReturns html
#' @export
plot_totals_page <- function() {
  mordew::widget_page()
}
```

The page sends `ui/initialize` to the client, then
`ui/notifications/initialized` once the client answers. When
`ui/notifications/tool-result` brings the result of the tool, it adds
the styles and scripts of each dependency, once per name, puts the HTML
of the widget in the page and draws it with htmlwidgets; a result in
error, or one without widget, shows its text. As the page of
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md),
it shows a line while the tool runs and the reason of a cancel, and
follows the theme of the client. It sends its size with
`ui/notifications/size-changed` whenever it changes, answers `ping` and
`ui/resource-teardown`, and answers any other request with the error
-32601. Its scripts are inline, which the default sandbox of the
specification allows. What a widget loads from outside, such as the
tiles of a leaflet map, needs its domains in `@mcpCsp resource`.

A widget that finds its files from the address of a file in its styles
breaks, since that address becomes a `data:` URI: leaflet does this for
the icon of its default markers, which show as a broken image.

## Trying a page

[`preview_apps()`](https://thinkr-open.github.io/mordew/reference/preview_apps.md)
shows the pages of the package in a browser, with no model and no client
to install:

``` r

mordew::preview_apps()
```

It starts the development version of the server, as
[`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
does, and serves a development client at `http://127.0.0.1:8100`: a web
page that does what a client does with the page of an MCP App. It lists
the tools that have an `@mcpApp`. Pick one, write its arguments as JSON
and call it: the development client reads the page with
`resources/read`, shows it and answers its `ui/initialize`. Once the
page sends `ui/notifications/initialized`, it sends the arguments in
`ui/notifications/tool-input`, calls the tool, then sends its result in
`ui/notifications/tool-result`, with the widget of an `@mcpWidget`. A
call that the server refuses, such as arguments that do not match the
schema, reaches the page as `ui/notifications/tool-cancelled`.

While the page is shown, the development client:

- relays its `tools/call` and its `resources/read` to the server, and
  refuses the call of a tool whose `@mcpVisibility` has no `app`;
- follows its height, from `ui/notifications/size-changed`, and gives it
  the width of its column;
- sends `ui/notifications/host-context-changed` when the theme changes,
  light or dark;
- answers `ping`, `ui/message` and `ui/update-model-context` with an
  empty result, since it has no conversation, and
  `ui/request-display-mode` with `inline`, its only mode;
- opens the `http` or `https` link of a `ui/open-link` in a new tab;
- sends `ui/resource-teardown` before it shows another page.

A log lists each message, between the page and the development client
and between the development client and the server: a line opens on the
message.

As the specification asks of a client that is a web page, the page runs
in a sandbox served from another origin, `http://127.0.0.1:8101`, the
next port. The sandbox is served under the content security policy of
the page: inline scripts and styles, images and media from `data:` URIs
and nothing from outside, plus the domains of its `@mcpCsp`. What the
policy blocks, such as a call to a server that `@mcpCsp connect` does
not name, shows as an error in the console of the browser. The frame of
the page gets its `@mcpPermission`, and no border with
`@mcpBorder false`; `@mcpDomain`, whose format each client sets, is not
applied.

The HTML of a page that
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
made is read at each call: after a change, call the tool again. A change
to R code, such as a tool or the function of a widget, needs
[`preview_apps()`](https://thinkr-open.github.io/mordew/reference/preview_apps.md)
restarted, after `devtools::document()` when roxygen tags changed. The
development client declares MCP Apps and nothing else: no form, sampling
or roots for the tools it calls.
