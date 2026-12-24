# Add a resource

Creates the resource file and its test file from templates. Its URI is
`<package>://<name>`. It stops, and writes nothing, when one of these
files already exists.

## Usage

``` r
add_resource(name, mordew_wd = get_mordew_wd())
```

## Arguments

- name:

  Name of the resource: a syntactic name that R does not already use,
  unlike `print` or `lm`.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Nothing: called to write the two files. A message gives the files
created and the next step.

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
#> Creating the directory /tmp/RtmpP775Ts/file19915cadeec3/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_resource(
  "surfaces",
  mordew_wd = path
)
#> Created:
#>   /tmp/RtmpP775Ts/file19915cadeec3/runlog/R/resource_surfaces.R
#>   /tmp/RtmpP775Ts/file19915cadeec3/runlog/tests/testthat/test-resource_surfaces.R
#> Next: write the title, the description, the content and the test, then run devtools::document() and devtools::test().
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "resource_surfaces.R" "run.R"              
```
