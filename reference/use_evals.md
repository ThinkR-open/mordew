# Set up the evals

Creates `dev/evals.R`, a script that checks, through Claude Code, that
the model calls the right tool with the right arguments, and
`.github/workflows/evals.yaml`, a workflow that runs it when started by
hand. Replace the example cases of the script with questions your users
ask, and add an `ANTHROPIC_API_KEY` secret to the repository for the
workflow.

## Usage

``` r
use_evals(pkg = ".")
```

## Arguments

- pkg:

  Path to the package.
