# Add a widget

Creates, from templates, the function that draws the value of a tool as
an htmlwidget, such as a plotly chart, the page that shows it, with the
URI `ui://<package>/<name>_page`, and their test files. For a page of
your own, use
[`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md).
It adds htmlwidgets and htmltools to the `Imports` of the package, which
the server needs to send the widget. It stops, and writes nothing, when
one of these files already exists.

## Usage

``` r
add_widget(name, mordew_wd = get_mordew_wd())
```

## Arguments

- name:

  Name of the widget: a syntactic name that R does not already use,
  unlike `print` or `lm`.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Nothing: called to write the four files. Messages give the files
created, the next step, and the tags to paste on the tool that shows the
widget.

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
#> Creating the directory /tmp/RtmpPMBSAv/file19af6a1ef6e6/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_widget(
  "plot_totals",
  mordew_wd = path
)
#> Added to the Imports of DESCRIPTION: htmlwidgets, htmltools.
#> Created:
#>   /tmp/RtmpPMBSAv/file19af6a1ef6e6/runlog/R/widget_plot_totals.R
#>   /tmp/RtmpPMBSAv/file19af6a1ef6e6/runlog/R/app_plot_totals_page.R
#>   /tmp/RtmpPMBSAv/file19af6a1ef6e6/runlog/tests/testthat/test-widget_plot_totals.R
#>   /tmp/RtmpPMBSAv/file19af6a1ef6e6/runlog/tests/testthat/test-app_plot_totals_page.R
#> Next: write the function, its test, and the title and description of the page, then run devtools::document() and devtools::test().
#> Paste on the tool that shows the page:
#> #' @mcpApp ui://runlog/plot_totals_page
#> #' @mcpWidget plot_totals
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "app_plot_totals_page.R" "run.R"                  "widget_plot_totals.R"  
```
