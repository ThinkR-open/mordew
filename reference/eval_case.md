# Describe an eval case

Describes a question to ask the model and the answers to accept.

## Usage

``` r
eval_case(question, ...)
```

## Arguments

- question:

  Question to ask the model.

- ...:

  Answers to accept, each a
  [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md),
  or a list of
  [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md)
  when the answer takes several calls. With no answer, the model must
  call no tool.

## Value

A list with elements `question` and `answers`.
