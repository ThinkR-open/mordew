# Set up the evals

Creates `dev/evals.R`, a script that checks, through Claude Code, that
the model calls the right tool with the right arguments, and
`.github/workflows/evals.yaml`, a workflow that runs it when started by
hand. Replace the example cases of the script with questions your users
ask, and add an `ANTHROPIC_API_KEY` secret to the repository for the
workflow.

## Usage

``` r
use_evals(mordew_wd = get_mordew_wd())
```

## Arguments

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Whether each of the two files was copied, as
[`file.copy()`](https://rdrr.io/r/base/files.html) gives it.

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
#> Creating the directory /tmp/RtmpIThr2z/file196a6b73eea0/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
use_evals(
  path
)
#> [1] TRUE TRUE
list.files(
  file.path(
    path,
    "dev"
  )
)
#> [1] "01_start.R"  "02_dev.R"    "03_deploy.R" "evals.R"    
```
