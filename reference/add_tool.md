# Add a tool

Creates the tool file and its test file from templates. It stops, and
writes nothing, when one of these files already exists.

## Usage

``` r
add_tool(name, mordew_wd = get_mordew_wd())
```

## Arguments

- name:

  Name of the tool: a syntactic name that R does not already use, unlike
  `print` or `lm`.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Nothing: called to write the two files.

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
#> Creating the directory /tmp/RtmpQftRwn/file1ab8748b36c0/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_tool(
  "longest_runs",
  mordew_wd = path
)
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "run.R"               "tool_longest_runs.R"
```
