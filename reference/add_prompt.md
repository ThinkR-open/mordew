# Add a prompt

Creates the prompt file, the text of the prompt in
`inst/mordew/prompts/<name>.md`, which the prompt reads, and its test
file, from templates. It stops, and writes nothing, when one of these
files already exists.

## Usage

``` r
add_prompt(name, mordew_wd = get_mordew_wd())
```

## Arguments

- name:

  Name of the prompt: a syntactic name that R does not already use,
  unlike `print` or `lm`.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Nothing: called to write the three files. A message gives the files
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
#> Creating the directory /tmp/RtmpYPOlXV/file18af18bbad5b/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_prompt(
  "review_run",
  mordew_wd = path
)
#> Created:
#>   /tmp/RtmpYPOlXV/file18af18bbad5b/runlog/R/prompt_review_run.R
#>   /tmp/RtmpYPOlXV/file18af18bbad5b/runlog/inst/mordew/prompts/review_run.md
#>   /tmp/RtmpYPOlXV/file18af18bbad5b/runlog/tests/testthat/test-prompt_review_run.R
#> Next: write the title, the description, the text and the test, then run devtools::document() and devtools::test().
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "prompt_review_run.R" "run.R"              
```
