# Add a tool

Creates the tool file and its test file from templates.

## Usage

``` r
add_tool(name, pkg = ".")
```

## Arguments

- name:

  Name of the tool.

- pkg:

  Path to the package.

## Value

Nothing: called to write the two files.

## Examples

``` r
path <- file.path(
  tempfile(),
  "runlog"
)
create_mordew(
  path
)
add_tool(
  "longest_runs",
  pkg = path
)
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "run.R"               "tool_longest_runs.R"
```
