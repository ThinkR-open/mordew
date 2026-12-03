# Add a prompt

Creates the prompt file, the text of the prompt in
`inst/mordew/prompts/<name>.md`, which the prompt reads, and its test
file, from templates.

## Usage

``` r
add_prompt(name, pkg = ".")
```

## Arguments

- name:

  Name of the prompt.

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
add_prompt(
  "review_run",
  pkg = path
)
list.files(
  file.path(
    path,
    "R"
  )
)
#> [1] "prompt_review_run.R" "run.R"              
```
