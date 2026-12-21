# Add the Posit Connect file

Writes `_server.yml` at the root of the package, with `engine: mordew`,
and keeps it out of the build. Posit Connect then serves the package
over HTTP through `{mordew}`, following plumber2's `_server.yml`
standard: deploy with
`rsconnect::deployAPI(".", contentCategory = "mcp")`. Connect
authenticates the clients itself, with its API keys.

## Usage

``` r
add_connect(mordew_wd = get_mordew_wd(), overwrite = FALSE)
```

## Arguments

- mordew_wd:

  Path to the package,
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  by default.

- overwrite:

  Whether to replace an existing file.

## Value

Nothing: called to write `_server.yml`.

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
#> Creating the directory /tmp/Rtmp5EuXWL/file18827385120b/runlog
#> Copying the skeleton
#> Naming the package runlog
#> Done. Next step: dev/01_start.R
add_connect(
  path
)
readLines(
  file.path(
    path,
    "_server.yml"
  )
)
#> [1] "engine: mordew"
```
