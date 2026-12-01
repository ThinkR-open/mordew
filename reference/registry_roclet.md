# Roclet generating the tool registry

Turns the `@mcpTool` functions of a package into its tool registry,
`mordew_registry`, its `@mcpResource` functions into `mordew_resources`,
and its `@mcpPrompt` functions into `mordew_prompts`. Enable it in the
package's `DESCRIPTION` with
`Roxygen: list(roclets = c("collate", "namespace", "rd", "mordew::registry_roclet"))`.

## Usage

``` r
registry_roclet()
```
