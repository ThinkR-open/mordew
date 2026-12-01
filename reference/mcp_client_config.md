# Configure an MCP client for the package

Writes the most restricted configuration each client allows for the
package's MCP server, and says what the restriction leaves out. The
server runs with the full path of the current `Rscript`, which a desktop
app may not find on its `PATH`.

## Usage

``` r
mcp_client_config(client = c("claude_code", "claude_desktop"), pkg = ".")
```

## Arguments

- client:

  `"claude_code"` for a Claude Code session restricted to the server,
  `"claude_desktop"` for Claude Desktop.

- pkg:

  Path to the package.

## Value

The configuration and its instructions, as lines of text.
