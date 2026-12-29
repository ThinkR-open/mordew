# mordewexample

This R package is an MCP server made with `{mordew}`: its functions
become the tools, resources and prompts that a model gets. The roxygen
block of a function is its MCP definition: the model reads the title, the
description and the `@param` of a tool to choose it and to call it.

## Where things are

- `R/`: one file per tool (`tool_*.R`), resource (`resource_*.R`), prompt
  (`prompt_*.R`), page (`app_*.R`) and widget (`widget_*.R`)
- `inst/mordew/instructions.md`: what the server tells every client; the
  texts of the prompts and the skills are next to it
- `inst/app/`: the HTML of the pages
- `inst/extdata/`: the data, read with `system.file("extdata", ...,
  package = "mordewexample")`. A helper that several functions share goes
  in a file of its own in `R/`.
- `dev/01_start.R`: run once by the developer. Until they have chosen a
  license there, `devtools::check()` gives a warning: ask them which one.
- `dev/02_dev.R`: the calls of the development loop, each with what it
  creates and what is left to write. Pick one, do not source the file.
- `dev/evals.R`: the questions that check which tool a model calls

Do not edit `R/mordew_registry.R`, `NAMESPACE` or `man/`:
`devtools::document()` writes them.

## Add or change a tool

Run the commands from the root of the package.

1. Create the files with `Rscript -e 'mordew::add_tool("name_of_tool")'`,
   not by hand. Resources, prompts, pages, widgets and skills have their
   own function in `dev/02_dev.R`.
2. Write the tests, then the function. The tests of a new file fail until
   they are written: fill them, do not delete them. Each argument of a
   tool needs a `@param` and a `@mcpType`, and `@mcpReturns` says what the
   function returns. An argument of a prompt needs a `@param` only, and
   comes as a string.
3. `Rscript -e 'devtools::document()'`, after every change to a roxygen
   block or to the arguments: without it the server keeps the old
   definition. It stops on a tag it cannot read, and on a function that
   still has the title or the description of its template: until every
   one is written, nothing is registered, and the tests answer `has no
   tool named`, `Resource not found` or `Unknown prompt`.
4. `Rscript -e 'devtools::test()'`. The definition of each tool is a
   snapshot: the first run records it, with a warning; when a later
   change is meant, accept it with `testthat::snapshot_accept()`.
5. `Rscript -e 'devtools::check()'` before a commit.

To see what a client gets from a tool:

```bash
Rscript -e 'devtools::load_all(); str(mordew::call_tool("name_of_tool", list(argument = "value"), package = "mordewexample"))'
```

`mordew::read_resource("mordewexample://name_of_resource", package = "mordewexample")`,
`mordew::get_prompt("name_of_prompt", list(argument = "value"), package = "mordewexample")`
and `mordew::complete_argument("name_of_prompt", "argument", "va", package = "mordewexample")`
do the same for a resource, a prompt and the completion of an argument.

## Rules

- The title, the description and the `@param` are what the model reads:
  when one changes, change the questions of `dev/evals.R` with it.
- An error reaches the model as text: `stop()` with a message that says
  what to change in the call.
- Never turn an argument into code (`eval()`, `parse()`, `system()`):
  `tests/testthat/test-check_tools.R` fails on it.
- `expect_hostile_safe()` really runs the tool, side effects included: use
  test data.
- `mordew::preview_apps()`, and `mordew::run_dev()` with an ellmer chat,
  run until a person closes them: do not start them yourself.
- `dev/evals.R` sends paid requests to a model, and `dev/03_deploy.R`
  puts the server online: ask before you run them.

## Documentation

- Types of the arguments: `Rscript -e '?mordew::types'`
- All the tags: <https://thinkr-open.github.io/mordew/articles/tools.md>
- Resources, prompts and skills:
  <https://thinkr-open.github.io/mordew/articles/resources-prompts.md>
- How to write a description that a model understands:
  <https://thinkr-open.github.io/mordew/articles/descriptions.md>
- The other articles and functions:
  <https://thinkr-open.github.io/mordew/llms.txt>
