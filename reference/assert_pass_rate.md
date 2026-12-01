# Stop when a case fails too often

Computes the pass rate of each case of
[`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
and stops, listing them, when some fall below `min`. A rate per case,
not overall: a case that always fails cannot hide among cases that pass.

## Usage

``` r
assert_pass_rate(results, min = 0.8)
```

## Arguments

- results:

  Results of
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md).

- min:

  Lowest pass rate accepted for each case, between 0 and 1.

## Value

`results`, invisibly.
