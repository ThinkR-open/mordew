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

## Details

The package comes with `dev/evals.R`, a script that checks, through
Claude Code, that the model calls the right tool with the right
arguments, and `.github/workflows/evals.yaml`, a workflow that runs it
when started by hand. Replace the example cases of the script with
questions your users ask, and add an `ANTHROPIC_API_KEY` secret to the
repository for the workflow.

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
#> Creating the directory /tmp/Rtmp8STYyJ/file18c86996e561/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
list.files(
  path
)
#> [1] "DESCRIPTION" "NAMESPACE"   "NEWS.md"     "R"           "dev"        
#> [6] "inst"        "tests"      
```
