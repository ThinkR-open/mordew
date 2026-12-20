# Install the development dependencies

Installs what the `dev/` scripts of a mordew package call: desc,
devtools, dockerfiler, pkgload, roxygen2, rsconnect, testthat and
usethis, when one is missing or older than the version mordew asks for.

## Usage

``` r
install_dev_deps(dev_deps = dev_packages())
```

## Arguments

- dev_deps:

  Packages to install when missing, or older than the version mordew
  asks for.

## Value

Nothing: called to install the packages.

## Examples

``` r
if (FALSE) { # \dontrun{
install_dev_deps()
} # }
```
