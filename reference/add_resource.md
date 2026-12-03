# Add a resource

Creates the resource file and its test file from templates. Its URI is
`<package>://<name>`.

## Usage

``` r
add_resource(name, pkg = ".")
```

## Arguments

- name:

  Name of the resource.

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
add_resource(
  "surfaces",
  pkg = path
)
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "resource_surfaces.R" "run.R"              
```
