# Describe a tool call

Describes a call the model is expected to make in an eval case.

## Usage

``` r
tool_call(...)
```

## Arguments

- ...:

  The name of the tool, first and without a name, then the arguments of
  the call, named: the model must pass exactly these. Wrap a value in
  [`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md)
  to accept part of it.

## Value

A list with elements `tool` and `args`.

## Examples

``` r
tool_call(
  "get_runs",
  year = 2024,
  type = "long"
)
#> $tool
#> [1] "get_runs"
#> 
#> $args
#> $args$year
#> [1] 2024
#> 
#> $args$type
#> [1] "long"
#> 
#> 
```
