# Add the Posit Connect file

Writes `_server.yml` at the root of the package, with `engine: mordew`,
and keeps it out of the build. Posit Connect then serves the package
over HTTP through `{mordew}`, following plumber2's `_server.yml`
standard: deploy with
`rsconnect::deployAPI(".", contentCategory = "mcp")`. Connect
authenticates the clients itself, with its API keys.

## Usage

``` r
add_connect(pkg = ".")
```

## Arguments

- pkg:

  Path to the package.

## Value

Nothing: called to write `_server.yml`.

## Examples

``` r
path <- file.path(
  tempfile(),
  "runlog"
)
create_mordew(
  path
)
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
