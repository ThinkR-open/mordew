# Add a skill

Creates `inst/mordew/skills/<name>/SKILL.md` from a template: the
instructions that tell the model how to use the tools of the server,
which the server serves as a skill.

## Usage

``` r
add_skill(name, mordew_wd = get_mordew_wd())
```

## Arguments

- name:

  Name of the skill: 1 to 64 lowercase letters, digits and single
  hyphens.

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

## Value

Nothing: called to write the `SKILL.md`. A message gives the files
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
#> Creating the directory /tmp/RtmpHzXv7K/file18b122f6e6d7/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_skill(
  "year-review",
  mordew_wd = path
)
#> Created:
#>   /tmp/RtmpHzXv7K/file18b122f6e6d7/runlog/inst/mordew/skills/year-review/SKILL.md
#> Next: write the description and the steps, then run devtools::test().
list.files(
  file.path(
    path,
    "inst",
    "mordew",
    "skills",
    "year-review"
  )
)
#> [1] "SKILL.md"
```
