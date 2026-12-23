# Add the Claude Code configuration file

Writes the configuration file of
[`mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/mcp_client_config.md)
for Claude Code at the root of the package, as `<package>.json`, and
adds it to `.Rbuildignore` and `.gitignore`: it holds the path of the
current `Rscript`, which differs from one machine to the next.

## Usage

``` r
add_mcp_client_config(mordew_wd = get_mordew_wd(), overwrite = FALSE)
```

## Arguments

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

- overwrite:

  Whether to replace an existing file.

## Value

Nothing: called to write the configuration file. A message gives the
file created and the next step.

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
#> Creating the directory /tmp/RtmpIRsLDq/file18c3590f7f1a/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_mcp_client_config(
  path,
  overwrite = TRUE
)
#> Created:
#>   /tmp/RtmpIRsLDq/file18c3590f7f1a/runlog/runlog.json
#> Next: install the package, then start Claude Code with the command that mordew::mcp_client_config() gives.
```
