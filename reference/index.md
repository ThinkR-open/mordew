# Package index

## Create a package

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  : Create a mordew package
- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  : Add a tool
- [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md)
  : Add a resource
- [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md)
  : Add a prompt
- [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  : Add an MCP App
- [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
  : Add a widget
- [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md)
  : Add a skill
- [`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md)
  : Add the Claude Code configuration file
- [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  : The folder of the package being developed
- [`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
  : Install the development dependencies
- [`registry_roclet()`](https://thinkr-open.github.io/mordew/reference/registry_roclet.md)
  : Roclet generating the tool registry

## Types of parameters and form fields

- [`type_string()`](https://thinkr-open.github.io/mordew/reference/types.md)
  [`type_integer()`](https://thinkr-open.github.io/mordew/reference/types.md)
  [`type_number()`](https://thinkr-open.github.io/mordew/reference/types.md)
  [`type_boolean()`](https://thinkr-open.github.io/mordew/reference/types.md)
  [`type_enum()`](https://thinkr-open.github.io/mordew/reference/types.md)
  [`type_array()`](https://thinkr-open.github.io/mordew/reference/types.md)
  [`type_object()`](https://thinkr-open.github.io/mordew/reference/types.md)
  : Types of parameters, fields and results

## Return values

- [`content_text()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  [`content_image()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  [`content_audio()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  [`content_resource_link()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  [`content_resource()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  [`content_annotations()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  : Content blocks of a tool result

## MCP Apps

- [`widget_page()`](https://thinkr-open.github.io/mordew/reference/widget_page.md)
  : The page that draws the widget of a tool

## While a function runs

- [`report_progress()`](https://thinkr-open.github.io/mordew/reference/report_progress.md)
  : Report the progress of a call
- [`log_message()`](https://thinkr-open.github.io/mordew/reference/log_message.md)
  : Send a log message to the client
- [`notify_resource_updated()`](https://thinkr-open.github.io/mordew/reference/notify_resource_updated.md)
  : Tell the clients that a resource changed
- [`trace_context()`](https://thinkr-open.github.io/mordew/reference/trace_context.md)
  : Get the OpenTelemetry trace context of the request
- [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  [`input_sample()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  [`input_roots()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  [`can_ask()`](https://thinkr-open.github.io/mordew/reference/ask.md) :
  Ask the client while a tool, a resource or a prompt runs
- [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
  : Ask the user to open a web page before the call can go on

## Serve

- [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  : Run an MCP server
- [`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  [`mcp_tool()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  [`mcp_resource()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  [`mcp_prompt()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  : Write an MCP server in code
- [`mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/mcp_client_config.md)
  : Configure an MCP client for the package

## Try and test

- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  : Call a tool through an MCP client
- [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md)
  : Read a resource through an MCP client
- [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md)
  : Get a prompt through an MCP client
- [`complete_argument()`](https://thinkr-open.github.io/mordew/reference/complete_argument.md)
  : Complete an argument through an MCP client
- [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  [`mcp_request()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  [`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  : Talk to an MCP server over stdio
- [`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
  : Try the tools with a model
- [`preview_apps()`](https://thinkr-open.github.io/mordew/reference/preview_apps.md)
  : Try the MCP Apps in a browser
- [`expect_tool_schema()`](https://thinkr-open.github.io/mordew/reference/expect_tool_schema.md)
  : Expect a tool definition to match its snapshot
- [`expect_tool_error()`](https://thinkr-open.github.io/mordew/reference/expect_tool_error.md)
  : Expect a tool to return an error result
- [`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md)
  : Expect a resource to be read through an MCP client
- [`expect_prompt()`](https://thinkr-open.github.io/mordew/reference/expect_prompt.md)
  : Expect a prompt to be got through an MCP client
- [`expect_structured_output()`](https://thinkr-open.github.io/mordew/reference/expect_structured_output.md)
  : Expect a tool to return structured content that matches its output
  schema
- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  : Expect a tool to answer extreme arguments
- [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
  : Expect a package to pass the official MCP conformance suite
- [`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md)
  : Check the tools for calls that run code

## Evals

- [`eval_case()`](https://thinkr-open.github.io/mordew/reference/eval_case.md)
  : Describe an eval case
- [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md)
  : Describe a tool call
- [`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md)
  : Accept part of an expected argument
- [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  : Run eval cases
- [`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md)
  : Stop when a case fails too often

## Deploy

- [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  : Add a Dockerfile
- [`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
  : Add the Posit Connect file
