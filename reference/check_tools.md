# Check the tools for calls that run code

Reads, without running it, the code of every function of the package,
tools and the helpers they call, and reports the calls through which an
argument of the model could become code:
[`eval()`](https://rdrr.io/r/base/eval.html),
[`eval.parent()`](https://rdrr.io/r/base/eval.html),
[`parse()`](https://rdrr.io/r/base/parse.html),
[`source()`](https://rdrr.io/r/base/source.html),
[`system()`](https://rdrr.io/r/base/system.html), `shell.exec()` and
similar.

## Usage

``` r
check_tools(package = testthat::testing_package())
```

## Arguments

- package:

  Package to check, by default the one being tested.

## Value

One line per function and denied call, such as
`"grep_runs() calls system()"`; none when the code is clean.

## Details

It only sees direct calls to these functions in the body of a function.
A function passed as a value (`lapply(x, eval)`), a call by name
(`do.call("system", ...)`), a call in a default argument, or another way
to run code ([`pipe()`](https://rdrr.io/r/base/connections.html),
[`glue::glue()`](https://glue.tidyverse.org/reference/glue.html),
[`rlang::eval_tidy()`](https://rlang.r-lib.org/reference/eval_tidy.html),
[`processx::run()`](http://processx.r-lib.org/reference/run.md)) goes
unnoticed: a clean result is not a proof.

## Examples

``` r
check_tools(
  "mordew"
)
#>  [1] "as_code() calls eval()"             "as_code() calls str2lang()"        
#>  [3] "code_entry() calls eval()"          "code_entry() calls parse()"        
#>  [5] "defined_names() calls parse()"      "launch_workers() calls system()"   
#>  [7] "output_schema() calls eval()"       "output_schema() calls str2lang()"  
#>  [9] "param_type() calls eval()"          "param_type() calls str2lang()"     
#> [11] "schema_keywords() calls eval()"     "schema_keywords() calls str2lang()"
#> [13] "served() calls source()"           
```
