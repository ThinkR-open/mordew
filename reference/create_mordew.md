# Create a mordew package

Copies the package template into `path`, names the package and opens it.

## Usage

``` r
create_mordew(
  path,
  package_name = basename(path),
  overwrite = FALSE,
  open = TRUE
)
```

## Arguments

- path:

  Directory to create.

- package_name:

  Name of the package.

- overwrite:

  Whether to delete and replace an existing `path`.

- open:

  Whether to open the package: as a project in RStudio, or by moving the
  working directory into it elsewhere.

## Value

Nothing: called to write the package.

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
#> Creating the directory /tmp/RtmpAnq64J/file199f374728a3/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
list.files(
  path
)
#> [1] "DESCRIPTION" "NAMESPACE"   "NEWS.md"     "R"           "dev"        
#> [6] "inst"        "tests"      
```
