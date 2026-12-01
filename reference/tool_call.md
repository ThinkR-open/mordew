# Describe a tool call

Describes a call the model is expected to make in an eval case.

## Usage

``` r
tool_call(tool, ...)
```

## Arguments

- tool:

  Name of the tool.

- ...:

  Arguments of the call, named. Wrap a value in
  [`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md)
  to accept part of it.

## Value

A list with elements `tool` and `args`.
