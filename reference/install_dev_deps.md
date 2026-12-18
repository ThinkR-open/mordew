# Install the development dependencies

Installs the missing packages among those mordew suggests, desc,
devtools, rsconnect and usethis: the tooling used while developing a
mordew package, and what its `dev/` scripts call.

## Usage

``` r
install_dev_deps(dev_deps = dev_packages())
```

## Arguments

- dev_deps:

  Packages to install when missing.

## Value

Nothing: called to install the packages.

## Examples

``` r
if (FALSE) { # \dontrun{
install_dev_deps()
} # }
```
