# Accept part of an expected argument

Marks an expected argument of an eval case: the model's value matches
when it is part of `x`, ignoring case.

## Usage

``` r
partial(x)
```

## Arguments

- x:

  Expected value, a string.

## Value

`x`, with class `partial`.

## Examples

``` r
tool_call(
  "weather",
  city = partial(
    "Brussels, Belgium"
  )
)
#> $tool
#> [1] "weather"
#> 
#> $args
#> $args$city
#> [1] "Brussels, Belgium"
#> attr(,"class")
#> [1] "partial"
#> 
#> 
```
