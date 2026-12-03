# Add a skill

Creates `inst/mordew/skills/<name>/SKILL.md` from a template: the
instructions that tell the model how to use the tools of the server,
which the server serves as a skill.

## Usage

``` r
add_skill(name, pkg = ".")
```

## Arguments

- name:

  Name of the skill: 1 to 64 lowercase letters, digits and single
  hyphens.

- pkg:

  Path to the package.

## Value

Nothing: called to write the `SKILL.md`.

## Examples

``` r
path <- file.path(
  tempfile(),
  "runlog"
)
create_mordew(
  path
)
add_skill(
  "year-review",
  pkg = path
)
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
