# Add an MCP App

Creates, from templates, the page of an MCP App in
`inst/app/<name>.html`, the resource that serves it, with the URI
`ui://<package>/<name>`, and its test file. The page already talks to
the client, and shows the result of the tool as text: its `draw()`
function is the one to write. To draw an htmlwidget without writing
JavaScript, use
[`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md).
It stops, and writes nothing, when one of these files already exists.

## Usage

``` r
add_app(name, mordew_wd = get_mordew_wd())
```

## Arguments

- name:

  Name of the app: a syntactic name that R does not already use, unlike
  `print` or `lm`.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Nothing: called to write the three files. Messages give the files
created, the next step, and the tag to paste on the tool that shows the
page.

## Examples

``` r
path <- file.path(
  tempfile(),
  "runlog"
)
create_mordew(
  path,
  open = FALSE
)
#> Creating the directory /tmp/RtmpPMBSAv/file19af4da40d8e/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_app(
  "year_chart",
  mordew_wd = path
)
#> Created:
#>   /tmp/RtmpPMBSAv/file19af4da40d8e/runlog/R/app_year_chart.R
#>   /tmp/RtmpPMBSAv/file19af4da40d8e/runlog/inst/app/year_chart.html
#>   /tmp/RtmpPMBSAv/file19af4da40d8e/runlog/tests/testthat/test-app_year_chart.R
#> Next: write the title, the description and draw(), then run devtools::document() and devtools::test().
#> Paste on the tool that shows the page:
#> #' @mcpApp ui://runlog/year_chart
list.files(
  file.path(
    path,
    "inst",
    "app"
  )
)
#> [1] "year_chart.html"
```
