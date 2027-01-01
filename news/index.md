# Changelog

## mordew 0.0.0.9186

- The roadmap of the README no longer plans an example of `@mcpDomain`
  in `runlog`: each client sets the format of its value
  ([\#224](https://github.com/ThinkR-open/mordew/issues/224)).

## mordew 0.0.0.9185

- `runlog`, the example package in `inst/runlog/`, has an example of
  each feature, with its test: the types of result, structured output,
  tools that write, questions to the user and to the client, tasks,
  progress, logs, resources, completion, prompts, MCP Apps and a widget.
  The Get started article lists them by feature
  ([\#224](https://github.com/ThinkR-open/mordew/issues/224)).

## mordew 0.0.0.9184

- The roadmap of the README plans to complete `runlog`, the example
  package, with everything
  [mordew](https://github.com/ThinkR-open/mordew) serves, and
  `mcprenoms`, an example that goes from a Shiny app to an MCP server,
  in place of a repository for `runlog`.

## mordew 0.0.0.9183

- The article on the HTTP transport explains the rate limits: one count
  for each session, and one that all the requests without a session
  share, among them those of every 2026-07-28 client.
- The roadmap of the README no longer lists the rows per session, the
  object store per session and the hex sticker.

## mordew 0.0.0.9182

- The roadmap of the README leaves the deployment of replicas (load
  balancer, a task store they share, docker-compose, Kubernetes) to a
  gateway in front of the server.

## mordew 0.0.0.9181

- [`complete_argument()`](https://thinkr-open.github.io/mordew/reference/complete_argument.md)
  asks the server of the package for the values of an argument through
  `completion/complete`, as
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
  [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md)
  and
  [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md)
  do for a tool, a resource and a prompt: of a prompt by its name, of a
  resource template by its URI template, with the arguments already
  filled in `context`
  ([\#223](https://github.com/ThinkR-open/mordew/issues/223)).

## mordew 0.0.0.9180

- A server behind a load balancer can have a name, given by
  `run_mcp_server(replica = )` or `MORDEW_REPLICA`: its session and task
  identifiers start with it, so that a proxy routes a request by reading
  a header. The ID of a URL elicitation starts with the name too: the
  page that copies it in the `Mcp-Name` header of its POST to
  `/elicitation/complete` is routed the same way. The Deployment article
  says how, and what replicas do not share
  ([\#222](https://github.com/ThinkR-open/mordew/issues/222)).

## mordew 0.0.0.9179

- The package has a hex logo, `man/figures/logo.png`, shown at the top
  of the README.

## mordew 0.0.0.9178

- A resource that returns `table` accepts `@mcpLimit rows <n>`, as a
  tool does; without it, it still shows its first 50 rows
  ([\#221](https://github.com/ThinkR-open/mordew/issues/221)).

## mordew 0.0.0.9177

- The continuous integration no longer checks the package on macOS: the
  job is commented out while GitHub has no macOS runner to give it.

## mordew 0.0.0.9176

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  writes an `AGENTS.md`, which tells coding agents where things are,
  what to run after a change and what to ask before, and a `CLAUDE.md`
  that imports it
  ([\#220](https://github.com/ThinkR-open/mordew/issues/220)).
- The `dev/02_dev.R` of a new package says what each call creates and
  what is left to write, and also calls `devtools::document()`,
  `devtools::test()`,
  [`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
  and
  [`preview_apps()`](https://thinkr-open.github.io/mordew/reference/preview_apps.md)
  ([\#220](https://github.com/ThinkR-open/mordew/issues/220)).
- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md),
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md),
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md),
  [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md),
  [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md),
  [`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md),
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  and
  [`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
  give the files they created and the next step, and the functions they
  write say what to return and how to take an argument
  ([\#220](https://github.com/ThinkR-open/mordew/issues/220)).
- A new package has a test that fails while its instructions, a prompt
  or a skill, its description included, still hold the text of the
  template, which the model would read
  ([\#220](https://github.com/ThinkR-open/mordew/issues/220)).
- The test of the page of
  [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
  no longer asks to write a file that does not exist
  ([\#220](https://github.com/ThinkR-open/mordew/issues/220)).
- The test file
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  writes also calls the tool through an MCP client and checks the text
  it sends. This test fails until it has the arguments of the call and
  the text expected.

## mordew 0.0.0.9175

- [`preview_apps()`](https://thinkr-open.github.io/mordew/reference/preview_apps.md)
  serves a development client for MCP Apps in the browser: it lists the
  tools that have an `@mcpApp`, shows the page of the one picked in a
  sandbox, under the content security policy of its `@mcpCsp`, calls the
  tool and gives the page its result, relays the calls of the page to
  the tools of `@mcpVisibility app`, and logs each message
  ([\#219](https://github.com/ThinkR-open/mordew/issues/219)).

## mordew 0.0.0.9174

- [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
  no longer takes an `id`: each call gets an ID of its own, `page-`
  followed by 16 random hexadecimal characters, which the package adds
  to the query of the URL as `elicitationId`. Two sessions sent to the
  same page no longer share an ID, so a POST to `/elicitation/complete`
  tells only the client that got it. A 2026-07-28 retry that declines a
  page, under a key that starts with `page-`, still gets an error
  ([\#146](https://github.com/ThinkR-open/mordew/issues/146)).

## mordew 0.0.0.9173

- A command line keeps the backslashes of a Windows path: only a
  backslash that the shell reads as an escape, before `"`, `$`, `` ` ``,
  another backslash or the end, is doubled.

## mordew 0.0.0.9172

- [`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
  reads the least versions of an installed
  [mordew](https://github.com/ThinkR-open/mordew), whose `Suggests`
  field breaks a line inside `(>= 3.0.0)`, and htmlwidgets joins the
  `Suggests` of [mordew](https://github.com/ThinkR-open/mordew), for the
  test of a package with a widget.

## mordew 0.0.0.9171

- Eleven passages of the documentation brought in line with the code
  ([\#218](https://github.com/ThinkR-open/mordew/issues/218)):
  `task_requests` counts `tasks/update` too; the `run.R` of a new
  package names the eleven options of
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md);
  the article on testing says that
  [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  writes `dev/evals.R` without the cases of runlog and that
  [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
  does not run on Windows; the coverage article lists the `tasks/*`
  methods; the getting started article tells
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md)
  and the `mordew.wd` option, and shows `.dockerignore` and
  `runlog.json`; the README tells no more phases and its roadmap no
  longer asks for the size of the pool. DESCRIPTION asks for ellmer
  0.3.0, and gives its `Language` and `SystemRequirements`.

## mordew 0.0.0.9170

- The article on servers in a script gives the default `timeout` of
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md),
  90 seconds, not 30
  ([\#213](https://github.com/ThinkR-open/mordew/issues/213)), and the
  article Why names the conformance suite of MCP as the client written
  by others that tests the protocol layer, not the MCP Inspector
  ([\#215](https://github.com/ThinkR-open/mordew/issues/215)).

## mordew 0.0.0.9169

- The `format-check` workflow installs Air 0.13.0, the version that
  `.github/CONTRIBUTING.md` asks for, instead of the latest one
  ([\#217](https://github.com/ThinkR-open/mordew/issues/217)).

## mordew 0.0.0.9168

- [`expect_tool_schema()`](https://thinkr-open.github.io/mordew/reference/expect_tool_schema.md),
  [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  and
  [`expect_structured_output()`](https://thinkr-open.github.io/mordew/reference/expect_structured_output.md)
  take a server script as `package`, as
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  does, where they stopped with “there is no package called”
  ([\#209](https://github.com/ThinkR-open/mordew/issues/209)).

## mordew 0.0.0.9167

- The `evals.yaml` workflow of a new package keeps `dev/evals.csv` as
  the artifact `evals` of its run, even when the evals fail, where the
  file was lost with the runner
  ([\#199](https://github.com/ThinkR-open/mordew/issues/199)).

## mordew 0.0.0.9166

- The registry roclet stops on a tool, a resource, a prompt or a page
  whose title or description is still the text of the template that
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  and the other `add_*()` functions write, such as “Title of the tool”,
  which the server served to clients
  ([\#198](https://github.com/ThinkR-open/mordew/issues/198)).

## mordew 0.0.0.9165

- [`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
  installs what the `dev/` scripts call, not the whole `Suggests` of
  [mordew](https://github.com/ThinkR-open/mordew) with its test
  dependencies, and installs a package older than the version
  [mordew](https://github.com/ThinkR-open/mordew) asks for, such as a
  dockerfiler before 1.0.1
  ([\#197](https://github.com/ThinkR-open/mordew/issues/197)).

## mordew 0.0.0.9164

- The command line that
  [`mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/mcp_client_config.md)
  and `run_dev(client = "claude")` print escapes `"`, `$`, `` ` `` and
  `\` in its arguments, so that a path holding them works in a shell.
  The article on clients says that
  [`mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/mcp_client_config.md)
  writes for Claude Code and Claude Desktop only
  ([\#194](https://github.com/ThinkR-open/mordew/issues/194)).

## mordew 0.0.0.9163

- The test that
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  writes fails while the `TODO` of `draw()` is in the page, where it
  passed on the page as written.
  [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
  adds htmlwidgets and htmltools to the `Imports` of the package
  ([\#187](https://github.com/ThinkR-open/mordew/issues/187)).

## mordew 0.0.0.9162

- The widget page and the page of
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  handle `ui/notifications/tool-input`, `tool-cancelled` and
  `host-context-changed`: they show a line while the tool runs and the
  reason of a cancel, and follow the theme and style variables of the
  client. A result in error, or a widget result without widget, shows
  its text instead of nothing, and the page of
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  calls a tool of the server with `callTool()`
  ([\#186](https://github.com/ThinkR-open/mordew/issues/186)).

## mordew 0.0.0.9161

- The articles say what results cannot carry: a resource has no MIME
  type other than its five kinds, so no CSV under `text/csv` and no PDF;
  a prompt makes `user` messages only; and only the rows of a table are
  capped, not the size of a result
  ([\#175](https://github.com/ThinkR-open/mordew/issues/175)).

## mordew 0.0.0.9160

- A `null` sent for an optional parameter of a tool or argument of a
  prompt, as a model often sends for an argument it leaves out, counts
  as absent: the function gets its default value, where the call got
  “must be of type”. A required one still cannot be `null`
  ([\#174](https://github.com/ThinkR-open/mordew/issues/174)).

## mordew 0.0.0.9159

- [`input_sample()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  takes every parameter of `sampling/createMessage`: `system_prompt`,
  `hints` and the cost, speed and intelligence priorities of the model,
  `include_context`, `temperature`, `stop_sequences` and `metadata`. It
  checks each one, `max_tokens` and `message` included, with an error
  that names it, and a request that includes context needs a client that
  declares it. A text of the model cut at its token limit no longer
  reaches an `@mcpSample` tool as a whole one: the call gets an
  `isError` result
  ([\#148](https://github.com/ThinkR-open/mordew/issues/148)).

## mordew 0.0.0.9158

- processx moves to `Imports`: it carries the client of
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md),
  [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md),
  [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md)
  and
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md).
  A function that needs pkgload, htmltools, ellmer or dockerfiler, which
  stay in `Suggests`, names the package to install when it is missing,
  instead of “there is no package called”
  ([\#216](https://github.com/ThinkR-open/mordew/issues/216)).

## mordew 0.0.0.9157

- The strings of a JSON result lose their terminal codes and control
  characters, in the text as in `structuredContent`, as every other text
  sent to clients does
  ([\#214](https://github.com/ThinkR-open/mordew/issues/214)).

## mordew 0.0.0.9156

- Four small gaps in the test helpers
  ([\#212](https://github.com/ThinkR-open/mordew/issues/212)):
  - `stream_tool_calls()` skips a message whose content is a string, and
    keeps the tools of the package only, its prefix removed at the
    start.
  - [`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md)
    sees [`eval.parent()`](https://rdrr.io/r/base/eval.html),
    `shell.exec()` and
    [`base::"system"`](https://rdrr.io/r/base/system.html), and leaves
    out the code under
    [`quote()`](https://rdrr.io/r/base/substitute.html).
  - [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
    asks for `npx` before it starts the server.
  - [`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md)
    looks at every text of the resource, and says when its contents are
    blobs only.

## mordew 0.0.0.9155

- The stdio client reads a large response in time: a response of 4 MB
  took 20 s, it now takes well under one.
  [`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  stops the processes the server started, as through `sh -c`, and
  [`mcp_request()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  sends a `notifications/` method as a notification, without an id.
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  sends a named vector of arguments as an object, and refuses an
  `answer` that is not a list, `"decline"` or `"cancel"`. The help says
  that the client speaks 2025-11-25 only, and that one answer serves
  every form of a tool
  ([\#210](https://github.com/ThinkR-open/mordew/issues/210)).

## mordew 0.0.0.9154

- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  tries more values: strings that are not ASCII, hold a line break,
  quotes or `../`, the extremes of a format such as a date, and 0 and -1
  for a number. A result without content no longer fails it with
  “subscript out of bounds”, and its help and the article say that the
  tool really runs, side effects included
  ([\#208](https://github.com/ThinkR-open/mordew/issues/208)).

## mordew 0.0.0.9153

- [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  keeps going when the client fails on a run: that run is failed, with
  the error in place of the calls, and the results so far are no longer
  lost. The results carry the number of each `case`, which
  [`print()`](https://rdrr.io/r/base/print.html) and
  [`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md)
  group by, so that two cases with the same question keep their own
  rate.
  [`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md)
  gives the runs that passed out of the runs of a case, rather than a
  rounded percentage, and lists the cases with runs that made extra
  calls ([\#211](https://github.com/ThinkR-open/mordew/issues/211)).

## mordew 0.0.0.9152

- [`expect_tool_error()`](https://thinkr-open.github.io/mordew/reference/expect_tool_error.md)
  fails on a worker that stopped or a timeout, which are not errors of
  the tool, and it refuses, as
  [`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md)
  and
  [`expect_prompt()`](https://thinkr-open.github.io/mordew/reference/expect_prompt.md)
  do, a `regexp` that is not one string
  ([\#207](https://github.com/ThinkR-open/mordew/issues/207)).

## mordew 0.0.0.9151

- `claude_tool_calls()` stops on a result of the CLI that is an error,
  such as “API Error: 529”, even when the CLI exits with 0: the run gave
  no call, and a case that expects no tool passed
  ([\#204](https://github.com/ThinkR-open/mordew/issues/204)).

## mordew 0.0.0.9150

- [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md)
  takes a parameter named `to`, `t` or `tool`: R matched these to its
  `tool` argument, and `tool_call("convert", to = "pdf")` stopped. The
  name of the tool is its first argument without a name
  ([\#206](https://github.com/ThinkR-open/mordew/issues/206)).

## mordew 0.0.0.9149

- The evals compare the arguments of a call as JSON holds them: `"2024"`
  no longer matches `2024`, an object matches with its keys, in any
  order, and `1e15` no longer matches `1e15 + 1`. Each call of an answer
  takes one call of the model: two identical expected calls need two
  ([\#205](https://github.com/ThinkR-open/mordew/issues/205)).

## mordew 0.0.0.9148

- `eval_case("q", list())` passes only when the model called no tool:
  the answer [`list()`](https://rdrr.io/r/base/list.html) takes no call,
  alone or next to other answers. It used to pass whatever the model
  called ([\#203](https://github.com/ThinkR-open/mordew/issues/203)).

## mordew 0.0.0.9147

- An empty recorded plot is told by its empty display list, not by the
  file the PNG device leaves: on Windows, the device writes a file for
  an empty plot too, and the error of 0.0.0.9122 did not come.

## mordew 0.0.0.9146

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  says what to do about a name or a folder it cannot take: it points to
  `package_name =` for a folder name that is not a valid package name,
  refuses the name of a package R already has, says when the folder
  cannot be created, and `overwrite = TRUE` refuses a folder that holds
  a `.git`, the working directory and the folders above it.
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  and the other `add_*()` ask for a name that is one string
  ([\#196](https://github.com/ThinkR-open/mordew/issues/196)).

## mordew 0.0.0.9145

- `run_dev("ellmer")` asks for `chat` before it starts the server, adds
  the instructions of the server once to a chat given again, and tells
  the model about each block for what it is: audio, a link to a resource
  or a resource, where every block that is not text was called an image
  ([\#195](https://github.com/ThinkR-open/mordew/issues/195)).

## mordew 0.0.0.9144

- The Dockerfile of
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  installs [mordew](https://github.com/ThinkR-open/mordew) from GitHub
  where dockerfiler wrote `remotes::install_version("mordew", ...)`,
  which cannot work while the package is not on CRAN
  ([\#193](https://github.com/ThinkR-open/mordew/issues/193)).

## mordew 0.0.0.9143

- [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  checks `host`, `port` and the settings that are whole numbers
  (`workers`, `queue`, `tasks`) before it starts the workers, with an
  error that names the argument
  ([\#191](https://github.com/ThinkR-open/mordew/issues/191)).

## mordew 0.0.0.9142

- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  and the other `add_*()` find a function the package already has by
  parsing the files of `R/`: a definition written with `=`, between
  backticks or indented no longer gets a second definition
  ([\#190](https://github.com/ThinkR-open/mordew/issues/190)).

## mordew 0.0.0.9141

- [`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
  and
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  refuse a folder that is not a package, as the other `add_*()` do, and
  keep an existing `_server.yml` or `Dockerfile` unless
  `overwrite = TRUE`, a new argument
  ([\#192](https://github.com/ThinkR-open/mordew/issues/192)).

## mordew 0.0.0.9140

- The article on MCP Apps says that a font a widget embeds as a `data:`
  URI may be blocked by the default content security policy of MCP Apps,
  which was seen in a browser and not checked in a real host
  ([\#180](https://github.com/ThinkR-open/mordew/issues/180)).

## mordew 0.0.0.9139

- The roclet refuses `@mcpDomain` with more than one domain, an
  `@mcpCsp` origin that carries a path, and `@mcpApp` with more than one
  page, each with a message that quotes what was written
  ([\#185](https://github.com/ThinkR-open/mordew/issues/185)).

## mordew 0.0.0.9138

- A widget whose dependency has `head`, `meta`, an `attachment` or a
  script of a `type` such as `module` gets an error that names the
  dependency and the field: these were dropped, and an ES module ran as
  a classic script
  ([\#182](https://github.com/ThinkR-open/mordew/issues/182)).

## mordew 0.0.0.9137

- The styles of a widget embed every form of
  [`url()`](https://rdrr.io/r/base/connections.html) and `@import`: with
  spaces, percent-encoded, with a fragment, an `.otf` font, and a style
  imported by another one, written in its place. A file that a style
  names and that is not found gets a `warning` log
  ([\#181](https://github.com/ThinkR-open/mordew/issues/181)).

## mordew 0.0.0.9136

- A widget whose dependency names a file that is missing, or not UTF-8,
  gets an error that names the dependency and the file, and a widget
  function that returns `NULL` gets an error instead of a blank page
  ([\#183](https://github.com/ThinkR-open/mordew/issues/183)).

## mordew 0.0.0.9135

- Eight unexpected parameters and files of the skills get an error of
  the protocol or a message that names the skill
  ([\#184](https://github.com/ThinkR-open/mordew/issues/184)):
  - `resources/directory/read` on a server without skills, and a `uri`
    that is an array, answer -32602.
  - A file removed after the start is not found, and no longer breaks
    the listing of its folder.
  - A file is read at a URI that encodes it another way, such as
    `%c3%a9`.
  - A resource of the package cannot take the URI of a file of a skill.
  - A frontmatter that is not valid YAML, or not fields, names its
    skill.
  - `.svg`, `.js`, `.css` and `.yaml` files get their type, whatever the
    case of the extension.
  - The article says that a change needs a restart, and that hidden
    files and a lowercase `skill.md` are not served.

## mordew 0.0.0.9134

- Seven small gaps in the roclet and the definitions
  ([\#163](https://github.com/ThinkR-open/mordew/issues/163)):
  - `@mcpSchema` writes a `required` given as a string as an array.
  - The registry keeps every digit of a number: `1/3` no longer comes
    back as `0.333333333333333`.
  - An explicit `@title` loses the spaces around it.
  - `@mcpTool` on a block without a function gets an error that names
    the file and the line.
  - “at least 1 character long”, not “1 characters”.
  - An `instructions.md` without a final line break gives no warning.
  - `served()` keeps the scripts of two folders apart, under the same
    relative path.
  - The article on tools says that roxygen markup is not converted.

## mordew 0.0.0.9133

- `@mcpIcon` takes the path of an image file of the package, from its
  root, and embeds it as a `data:` URI. It refuses `https:` alone, an
  empty `sizes=`, a `mimeType` that is not an image type, and says that
  a data URI holds no space; `mcp_server(icons = "")` gets an error that
  names the icon
  ([\#162](https://github.com/ThinkR-open/mordew/issues/162)).

## mordew 0.0.0.9132

- `@param x,y` describes both parameters of a tool or a prompt, as
  roxygen2 reads it, and a parameter left to `@inheritParams` gets an
  error that says a tool needs its own `@param`
  ([\#160](https://github.com/ThinkR-open/mordew/issues/160)).

## mordew 0.0.0.9131

- The roclet refuses a tool or a prompt whose function takes `...`,
  which became a required property named `"..."`, or a parameter named
  `.required` or `.description`, which left the schema
  ([\#154](https://github.com/ThinkR-open/mordew/issues/154),
  [\#155](https://github.com/ThinkR-open/mordew/issues/155)).

## mordew 0.0.0.9130

- [`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
  [`mcp_tool()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
  [`mcp_resource()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  and
  [`mcp_prompt()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  check their arguments as the roclet does, with errors that name the
  argument: a `name`, `version` or `instructions` that is not a string,
  `skills` that is not a folder, entries given without
  [`list()`](https://rdrr.io/r/base/list.html), a name that is not
  syntactic, a title of several lines, an empty description of a
  parameter. A description of several paragraphs is kept whole
  ([\#161](https://github.com/ThinkR-open/mordew/issues/161)).

## mordew 0.0.0.9129

- The `type_*()` functions refuse the arguments that gave a wrong
  schema, with an error that names the argument: values of
  [`type_enum()`](https://thinkr-open.github.io/mordew/reference/types.md)
  that are not distinct strings, a bound that is `NA`, infinite, or not
  whole for an integer, a field of
  [`type_object()`](https://thinkr-open.github.io/mordew/reference/types.md)
  without a name or that is not a type, items of
  [`type_array()`](https://thinkr-open.github.io/mordew/reference/types.md)
  that are not a type, and a `required`, `description` or `format` of
  the wrong kind
  ([\#156](https://github.com/ThinkR-open/mordew/issues/156)).

## mordew 0.0.0.9128

- A negative default, such as `days = -5`, is checked against its
  `@mcpType` and offered in the form of `@mcpElicit`, as a positive one
  is: R reads it as a call, which the roclet skipped
  ([\#157](https://github.com/ThinkR-open/mordew/issues/157)).

## mordew 0.0.0.9127

- The roclet stops on an `@mcpComplete` or an `@mcpWidget` that names a
  function the package does not have, which only failed at the call, and
  on two `@mcpComplete` for one argument
  ([\#153](https://github.com/ThinkR-open/mordew/issues/153)).

## mordew 0.0.0.9126

- The roclet refuses a tag value given twice: the same parameter in two
  `@mcpElicit`, the same permission twice in `@mcpPermission`, and a
  variable that comes twice in a URI template
  ([\#159](https://github.com/ThinkR-open/mordew/issues/159)).

## mordew 0.0.0.9125

- The roclet stops, naming the function and the tag, on a known `@mcp*`
  tag it cannot read, such as `@mcpTask` without a value, on a tag that
  comes once given twice, and on a tag of another kind, such as
  `@mcpCsp` on a tool: the function used to be served with a property
  less ([\#151](https://github.com/ThinkR-open/mordew/issues/151)).

## mordew 0.0.0.9124

- The roclet refuses one block that is both a tool and a prompt, or any
  two kinds, as it refuses two blocks on the same function
  ([\#158](https://github.com/ThinkR-open/mordew/issues/158)).

## mordew 0.0.0.9123

- The roclet refuses `@mcpLimit rows` beyond 2147483647, which R reads
  as `NA` and which removed the cap on the rows of the table
  ([\#152](https://github.com/ThinkR-open/mordew/issues/152)).

## mordew 0.0.0.9122

- A tool tagged `@mcpReturns image` that returns an empty recorded plot
  gets an error that says so and how to record it, instead of “cannot
  open the connection”
  ([\#173](https://github.com/ThinkR-open/mordew/issues/173)).

## mordew 0.0.0.9121

- `format = "date-time"` refuses a time or an offset that does not
  exist, such as `T99:99:99` or `+99:99`; it takes the leap second `:60`
  ([\#169](https://github.com/ThinkR-open/mordew/issues/169)).

## mordew 0.0.0.9120

- The `content_*()` functions check their required fields and name the
  argument at fault: a `uri` or `name` that is not a string, a
  `last_modified` that is not a date-time, a `Date` or an ISO 8601
  string, `annotations` not made by
  [`content_annotations()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md),
  a file that does not exist, a text that holds `NA`. A `Date` goes as
  its midnight UTC, and a tool tagged `@mcpReturns content` may return
  one block without [`list()`](https://rdrr.io/r/base/list.html)
  ([\#172](https://github.com/ThinkR-open/mordew/issues/172)).

## mordew 0.0.0.9119

- Tables and the bounds in validation messages write numbers in full:
  `100000`, not `1e+05`. A table also writes its times with their hour
  and time zone, a matrix column on one line per row, and a `\r\n` in a
  cell as a space
  ([\#170](https://github.com/ThinkR-open/mordew/issues/170)).

## mordew 0.0.0.9118

- The article on tools says that a
  [`type_integer()`](https://thinkr-open.github.io/mordew/reference/types.md)
  field of a structured result keeps R’s integer range, so that a larger
  whole number goes in a
  [`type_number()`](https://thinkr-open.github.io/mordew/reference/types.md),
  and that an optional field without a value is left out rather than set
  to `NULL` ([\#171](https://github.com/ThinkR-open/mordew/issues/171)).

## mordew 0.0.0.9117

- [`log_message()`](https://thinkr-open.github.io/mordew/reference/log_message.md)
  drops a log that JSON cannot write, such as a list that holds an
  environment, rather than failing the tool that logs it
  ([\#166](https://github.com/ThinkR-open/mordew/issues/166)).

## mordew 0.0.0.9116

- A text that is not UTF-8, in an error or a result, reaches the client
  with its odd bytes shown as `<e9>`, rather than losing the error to
  “input string 1 is invalid UTF-8”. An error always sends one text: an
  empty message says that the tool failed without saying why, and a
  message of several lines is joined
  ([\#168](https://github.com/ThinkR-open/mordew/issues/168)).

## mordew 0.0.0.9115

- [`type_string()`](https://thinkr-open.github.io/mordew/reference/types.md),
  and so the roclet, refuses a `pattern` that does not compile, and an
  error of the validation of the arguments comes back as an `isError`
  result rather than as a worker that stopped
  ([\#167](https://github.com/ThinkR-open/mordew/issues/167)).

## mordew 0.0.0.9114

- Arguments with a name given twice, such as `{"n":1,"n":2}` or a field
  repeated in an object, are refused before the function runs: the
  second value is no longer left unchecked, and the client no longer
  gets a raw R error
  ([\#165](https://github.com/ThinkR-open/mordew/issues/165)).

## mordew 0.0.0.9113

- Eight small gaps in the questions to the client
  ([\#149](https://github.com/ThinkR-open/mordew/issues/149)):
  - The arguments in the question of `@mcpConfirm` are written without
    scientific notation: “Delete run 100000?”, not “Delete run 1e+05?”.
  - [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
    takes a scheme in capitals, refuses a URL with control characters,
    and cleans its `message` as `@mcpConfirm` does.
  - `resources/unsubscribe` takes a URI the server no longer knows.
  - The articles say what stays as it is: the answers to
    [`input_sample()`](https://thinkr-open.github.io/mordew/reference/ask.md)
    and
    [`input_roots()`](https://thinkr-open.github.io/mordew/reference/ask.md)
    come unchecked, `requestState` has no size limit, an answer that
    does not fit ends a 2026-07-28 task with no second try, a default of
    several items stays out of the form, a template is a URI it matches,
    and the server cannot tell a token in the query of a URL.

## mordew 0.0.0.9112

- [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md) stops
  on a key that a call already gave to another request, with an error
  that names the key: the second request no longer gets the answer to
  the first, or an error about a form the user never saw
  ([\#147](https://github.com/ThinkR-open/mordew/issues/147)).

## mordew 0.0.0.9111

- In 2026-07-28, the user confirms a tool tagged `@mcpConfirm` once,
  even when the tool then calls
  [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md): the
  confirmation that the `requestState` carries is no longer asked again
  ([\#145](https://github.com/ThinkR-open/mordew/issues/145)).

## mordew 0.0.0.9110

- A cancellation whose `requestId` is the same JSON number as the id of
  a request, written `7.0` for `7`, cancels that request
  ([\#142](https://github.com/ThinkR-open/mordew/issues/142)).

## mordew 0.0.0.9109

- A response carries the id of its request digit for digit: an id of 16
  digits such as `1700000000000001` no longer comes back as `1.7e+15`.
  An id beyond 2^53, which R cannot hold exactly, gets an invalid
  request error
  ([\#135](https://github.com/ThinkR-open/mordew/issues/135)).

## mordew 0.0.0.9108

- What a server script prints while it loads, with
  [`cat()`](https://rdrr.io/r/base/cat.html) or
  [`print()`](https://rdrr.io/r/base/print.html), goes to stderr: over
  stdio, it no longer comes out on stdout before the answer to
  `initialize`
  ([\#139](https://github.com/ThinkR-open/mordew/issues/139)).

## mordew 0.0.0.9107

- The last progress a function reports reaches the client before its
  answer, even when the limit of ten notifications per second held it
  back: a progress bar no longer stays at 1/300 when the tool has
  finished ([\#141](https://github.com/ThinkR-open/mordew/issues/141)).

## mordew 0.0.0.9106

- [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  starts its workers without `MORDEW_STATE_KEY`, as without
  `MORDEW_TOKEN`: a tool can no longer read the key that signs the
  `requestState` of 2026-07-28
  ([\#140](https://github.com/ThinkR-open/mordew/issues/140)).

## mordew 0.0.0.9105

- A call that times out keeps its place in the pool until a worker is
  free again: the next calls no longer go to a worker still busy with
  code slow to stop, where their own timeout ran out before they
  started, with the message that the tool did not finish
  ([\#138](https://github.com/ThinkR-open/mordew/issues/138)).

## mordew 0.0.0.9104

- The tasks of an HTTP session stop with it, when the client ends it or
  it expires: they used to run on, keeping their workers, though nobody
  could read or cancel them any more
  ([\#137](https://github.com/ThinkR-open/mordew/issues/137)).

## mordew 0.0.0.9103

- A task is stopped as soon as its time to live ends: it used to run on
  until the next request about tasks, keeping its worker
  ([\#136](https://github.com/ThinkR-open/mordew/issues/136)).

## mordew 0.0.0.9102

- The URI of a file of a skill encodes its `%` too: a file named
  `%41.md` no longer gets the URI of `A.md`, and a name such as
  `a b%20c.md` can be read
  ([\#176](https://github.com/ThinkR-open/mordew/issues/176)).

## mordew 0.0.0.9101

- A skill with a file the server cannot read, such as a broken link,
  stops the server with an error that names the skill and the file,
  instead of “missing value where TRUE/FALSE needed”
  ([\#177](https://github.com/ThinkR-open/mordew/issues/177)).

## mordew 0.0.0.9100

- The frontmatter of a skill is read as text: a name such as `yes`,
  `123` or `0x1f`, which YAML reads as a boolean or a number, no longer
  stops the server, and
  [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md)
  writes the name between quotes
  ([\#178](https://github.com/ThinkR-open/mordew/issues/178)).

## mordew 0.0.0.9099

- An accepted answer to a form whose `content` is not an object, such as
  `42` or `"pwned"`, does not fit the form: it no longer gets round the
  validation, which let it reach the tool as positional arguments
  ([\#144](https://github.com/ThinkR-open/mordew/issues/144)).

## mordew 0.0.0.9098

- The workers run with their stdout discarded: over stdio, what a
  process started by a tool writes to stdout no longer reaches the
  JSON-RPC stream of the server.
  [mordew](https://github.com/ThinkR-open/mordew) launches them itself,
  through
  [`mirai::launch_remote()`](https://mirai.r-lib.org/reference/launch_local.html)
  ([\#131](https://github.com/ThinkR-open/mordew/issues/131)).

## mordew 0.0.0.9097

- The registry roclet writes a name that is not ASCII, such as a
  parameter `année` or a URI `runlog://café/x`, as a quoted key:
  `R/mordew_registry.R` parses again, and `document()` no longer fails
  on it ([\#150](https://github.com/ThinkR-open/mordew/issues/150)).

## mordew 0.0.0.9096

- A widget function that fails no longer turns the result of its tool
  into an error: the client gets the result without its widget, and an
  `error` log that names the widget
  ([\#179](https://github.com/ThinkR-open/mordew/issues/179)).

## mordew 0.0.0.9095

- Over stdio, when the input closes, the server ends the calls that wait
  for an answer of the client, such as the confirmation of
  `@mcpConfirm`, then stops: it used to wait for that answer for ever,
  with its workers
  ([\#133](https://github.com/ThinkR-open/mordew/issues/133)).

## mordew 0.0.0.9094

- [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
  stops on every scenario that ran no check, and names it: a scenario
  that crashes, or a typo in its name, no longer passes as long as
  another scenario ran
  ([\#202](https://github.com/ThinkR-open/mordew/issues/202)).

## mordew 0.0.0.9093

- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  starts its server without a rate limit on the tool calls, so that
  every call runs the tool: beyond 10 calls a second, the server
  answered in its place and the expectation passed. A tool that runs
  past the timeout of the server now fails it too
  ([\#201](https://github.com/ThinkR-open/mordew/issues/201)).

## mordew 0.0.0.9092

- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md),
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md),
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  and
  [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
  refuse a name R already uses, in base R or a package R attaches by
  default, such as `print` or `lm`, and `...` or `..1`: the function of
  the package would hide it
  ([\#188](https://github.com/ThinkR-open/mordew/issues/188)).

## mordew 0.0.0.9091

- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md),
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md),
  [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  and
  [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
  check every file they would write before they write any: an existing
  test file, or the text of a prompt, is no longer replaced by its
  template ([\#189](https://github.com/ThinkR-open/mordew/issues/189)).

## mordew 0.0.0.9090

- `completion/complete` sends the values of a completion function as an
  array of strings: a named vector no longer becomes a JSON object, and
  its `NA` values are dropped
  ([\#164](https://github.com/ThinkR-open/mordew/issues/164)).

## mordew 0.0.0.9089

- A form without fields, from `@mcpConfirm` on a tool without parameters
  or from
  [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md),
  sends `"properties":{}`, an object as the MCP schema wants, not `null`
  or `[]`.
  [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  refuses a field without a name
  ([\#143](https://github.com/ThinkR-open/mordew/issues/143)).

## mordew 0.0.0.9088

- `run_mcp_server(timeout = Inf)` sets no time limit on the calls, and
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  refuses a timeout its workers cannot take: 0 or less, or more than
  2147483 seconds. Before, `Inf`, 0 and such large values made every
  call fail at once
  ([\#134](https://github.com/ThinkR-open/mordew/issues/134)).

## mordew 0.0.0.9087

- A worker stopped by a task is replaced, as one stopped by a direct
  call is: the pool no longer loses a worker for each task that kills
  its own ([\#132](https://github.com/ThinkR-open/mordew/issues/132)).

## mordew 0.0.0.9086

- `devtools::test()` passes on the sources again: no test helper has the
  name of a function of the package, and a test checks it
  ([\#200](https://github.com/ThinkR-open/mordew/issues/200)).

## mordew 0.0.0.9085

- The results of
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  print, for each question, how many runs did the same thing, their
  result and the tools the model called. When a run failed, they also
  print the answers expected, from a new `expected` column.

## mordew 0.0.0.9083

- The `dev/evals.R` of a new package writes the results of the evals to
  `dev/evals.csv`, one row per run, before it stops on a failed case
  ([\#130](https://github.com/ThinkR-open/mordew/issues/130)).

## mordew 0.0.0.9082

- The `dev/evals.R` of a new package prints the results of
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  without the arguments of the former table.

## mordew 0.0.0.9081

- The results of
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  print one line per question, with its score. The questions with a
  failed run or too many calls come last, with the calls of the model,
  grouped and counted.
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) gives
  the full table
  ([\#128](https://github.com/ThinkR-open/mordew/issues/128)).

## mordew 0.0.0.9080

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  creates the evals of the package: `dev/evals.R`, which `dev/02_dev.R`
  opens to fill, and the workflow that runs it. `use_evals()` is
  removed: a package that does not have these files yet copies them by
  hand ([\#129](https://github.com/ThinkR-open/mordew/issues/129)).

## mordew 0.0.0.9079

- [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  takes a `client`: the function that asks a model the questions and
  returns its tool calls. Claude Code stays the default.

## mordew 0.0.0.9078

- [`add_app()`](https://thinkr-open.github.io/mordew/reference/add_app.md)
  creates the page of an MCP App, which already talks to the client, the
  resource that serves it and its test, and gives the tag to paste on
  the tool ([\#127](https://github.com/ThinkR-open/mordew/issues/127)).
- [`add_widget()`](https://thinkr-open.github.io/mordew/reference/add_widget.md)
  creates the function that draws an htmlwidget, the page that shows it
  and their tests, and gives the tags to paste on the tool
  ([\#127](https://github.com/ThinkR-open/mordew/issues/127)).
- The `dev/02_dev.R` of a new package calls both.

## mordew 0.0.0.9077

- The test of `stdin_input()` waits for its socket to be connected
  before sending a line: it failed at random on a loaded machine.

## mordew 0.0.0.9076

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  says what it does, step by step, and opens the new package: as a
  project in RStudio, or by moving the working directory into it
  elsewhere. `open = FALSE` turns this off
  ([\#124](https://github.com/ThinkR-open/mordew/issues/124)).
- [`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
  says which packages it installs, or that they are all installed
  already. It also installs desc and usethis, which `dev/01_start.R`
  calls ([\#125](https://github.com/ThinkR-open/mordew/issues/125)).
- The `dev/01_start.R` of a new package goes through the first steps:
  the `DESCRIPTION`, the license, the README, git and its remote, then
  `dev/02_dev.R`. The package also comes with a `NEWS.md`
  ([\#126](https://github.com/ThinkR-open/mordew/issues/126)).

## mordew 0.0.0.9075

- `dev-checks.yaml` measures the coverage, and fails when a line has
  none ([\#51](https://github.com/ThinkR-open/mordew/issues/51)).

## mordew 0.0.0.9074

- [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  checks its settings through `check_settings()`
  ([\#122](https://github.com/ThinkR-open/mordew/issues/122)). The
  messages do not change.

## mordew 0.0.0.9073

- `dispatch()` sorts the messages, and `start_call()` starts a call in a
  worker ([\#122](https://github.com/ThinkR-open/mordew/issues/122)).
  Nothing changes for the clients.

## mordew 0.0.0.9072

- `handle_http()` sorts the requests, `answer_post()` answers a POST and
  `open_session()` opens a session
  ([\#122](https://github.com/ThinkR-open/mordew/issues/122)). Nothing
  changes for the clients.

## mordew 0.0.0.9071

- The limits of an argument (`minimum`, `pattern`, `maxItems`…) are a
  list of rules, `argument_rules()`, that `argument_problem()` goes
  through ([\#122](https://github.com/ThinkR-open/mordew/issues/122)).
  The messages do not change.

## mordew 0.0.0.9070

- `R/registry_roclet.R` is split by role: reading the tags, building the
  entry of a tool, a resource or a prompt, and writing the registry
  ([\#122](https://github.com/ThinkR-open/mordew/issues/122)). No
  function changes.

## mordew 0.0.0.9069

- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  loses its argument `client`, and the call through the MCP Inspector
  with it ([\#123](https://github.com/ThinkR-open/mordew/issues/123)).
  [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
  checks the server with a client written by others.

## mordew 0.0.0.9068

- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  loses its argument `transport`, which took `"stdio"` only
  ([\#123](https://github.com/ThinkR-open/mordew/issues/123)).
- Cancelling a call that asks the client several requests cancels the
  ones still waiting. Once one of them had its answer, the cancellation
  failed and the others stayed open at the client.
- The style of a widget (`@mcpWidget`) embeds a `.webp` image with its
  own MIME type.
- The path of a request is shorter
  ([\#123](https://github.com/ThinkR-open/mordew/issues/123)): the front
  always hands the calls to its workers, `validate_arguments()` returns
  the problem it finds, and `@mcpConfirm`, `@mcpSample` and
  [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md) ask
  the client through the same code.

## mordew 0.0.0.9067

- A message is read and checked once, when it arrives, then passed on
  decoded, to the workers too
  ([\#123](https://github.com/ThinkR-open/mordew/issues/123)). A request
  whose `params` are not an object gets -32602 whatever its method:
  `ping` and the lists answered it as if it had none.

## mordew 0.0.0.9066

- The files of `R/` are in layers: a file only calls the files below it,
  from the messages up to the transports, and a test fails when two
  files call each other again
  ([\#112](https://github.com/ThinkR-open/mordew/issues/112)). Nothing
  changes for a server.

## mordew 0.0.0.9065

- A server leaves the session as it found it when it stops:
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  puts `R_LIBS` back, which it sets for its workers, and the entry point
  of Posit Connect puts the library paths back, to which it adds the
  temporary library of the deployed package.

## mordew 0.0.0.9064

- `DESCRIPTION` says that
  [mordew](https://github.com/ThinkR-open/mordew) needs R 4.1.0 or
  later, the version that promises 1.5.0 asks for, and gives the address
  of the MCP specification.

## mordew 0.0.0.9063

- [mordew](https://github.com/ThinkR-open/mordew) needs nanonext 1.10.4
  or later: the condition variable that keeps a server reading when
  messages come back to back (0.0.0.9060) relies on a fix of that
  version.

## mordew 0.0.0.9062

- A progress or a log that a tool running as a task sends just before it
  returns reaches the client before the status that ends the task: the
  task stays `working` until the end marker of its worker, one second at
  most. Such a notification was sometimes lost, when the result of the
  worker reached the front first.

## mordew 0.0.0.9061

- A progress or a log that a tool, a resource, a prompt or a completion
  function sends just before it returns reaches the client before the
  answer of the call: the worker ends the notifications of a call with a
  marker, and the front holds the answer until that marker, one second
  at most. Such a notification was sometimes lost, when the answer
  reached the front first. The worker gives up on the marker after one
  second too, when the front does not read it.

## mordew 0.0.0.9060

- A server keeps reading when messages come back to back: the requests
  of a client over stdio, and the progress and the logs that the workers
  send to the front. Each of these two reads now goes with a condition
  variable of nanonext. Without one, with nanonext 1.10.4, a read was
  sometimes never delivered, and the server then stopped reading: over
  stdio it answered no request any more, and no progress or log of a
  worker reached a client.

## mordew 0.0.0.9059

- The vignettes “Security” and “Why
  [mordew](https://github.com/ThinkR-open/mordew)” link to RAppArmor
  with the canonical URL of a CRAN package, which
  `R CMD check --as-cran` asks for.

## mordew 0.0.0.9058

- dockerfiler 1.0.1 or later is on CRAN: `DESCRIPTION` has no `Remotes`
  any more, and the error of
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  with an older dockerfiler says to install it with
  `install.packages("dockerfiler")`.

## mordew 0.0.0.9057

- The vignette “Deployment” draws the path of a request: from the client
  to the front, then through the bounded queue to the workers.

## mordew 0.0.0.9056

- A vignette, “Writing tool descriptions”: where the title, the
  description, the `@param` tags and the instructions of the server go,
  what the tools of `runlog` write in them, and how evals measure them.

## mordew 0.0.0.9055

- The clients of
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
  [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md),
  [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md),
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md),
  [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  and
  [`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
  wait 90 seconds for an answer by default, where they waited 30: the
  server lets a call run 60 seconds, so a call of 45 seconds failed on
  the side of the client.

## mordew 0.0.0.9054

- A request whose text is the path of a file or a URL gets -32700, as
  any text that is not JSON:
  [`jsonlite::fromJSON()`](https://rdrr.io/pkg/jsonlite/man/fromJSON.html)
  opened that file or that URL. The client of
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  and the channel of the notifications of the workers parse what they
  receive the same way.

- The page of
  [`widget_page()`](https://thinkr-open.github.io/mordew/reference/widget_page.md)
  names itself in `appInfo` in its `ui/initialize`, as the schema of MCP
  Apps asks: it sent `clientInfo` and `capabilities`, which a client
  that validates the request refuses.

- A request whose handling fails in the front gets -32603, “Internal
  error”, and the R error goes to stderr; over HTTP, a request the
  server cannot read gets 500. Such a request got no response:
  `skills/get` with `params` that are not an object, or
  `resources/directory/read` on a server without skills.

- The front keeps reading the channel of the notifications of the
  workers after a message it fails to forward, and writes the error on
  stderr: one such message stopped progress, logs and resource updates
  for every client until the server restarted.

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  refuses a `path` that is an existing file, as it refuses a folder:
  without `overwrite = TRUE`, it deleted that file.

- [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md)
  refuses a name that is not the name of a skill, 1 to 64 lowercase
  letters, digits and single hyphens, and a skill that already exists: a
  name such as `../../outside` wrote out of the skills folder, and a
  second call put the template back over an edited `SKILL.md`.

- The base64 of an image, of a sound, of the blob of a resource or of a
  file of a skill, of a file embedded in the styles of a widget and of a
  `requestState` is on one line:
  [`jsonlite::base64_enc()`](https://rdrr.io/pkg/jsonlite/man/base64.html)
  breaks it every 76 characters.

- A tool with `@mcpOutput` that returns an empty list, or a list without
  names, gets an `isError` result: its `structuredContent` went out as
  an array, against the `outputSchema` of the tool.

- The tests refuse a token of the same length with another content, and
  read `bearer` in lowercase: none failed when the token was only
  compared by its length.

- The tests refuse the origins that only start like a local one, such as
  `http://localhost.evil.com`: none failed when the end of the `Origin`
  was not checked.

- [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
  stops when the suite ran no check, as when `npx` fails without
  network: it passed, with zero failed check.

- An eval case accepts a round number whatever its type: `1e5` expected
  was refused against `100000` called by the model, since the two were
  compared as the texts `"1e+05"` and `"100000"`.

- A
  [`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md)
  argument of an eval case refuses a value of the model that is not one
  string, such as an array or `null`: it stopped
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  with an error, and the results of the runs already made were lost.

- [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  checks the answer to a form of
  [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  against the form, as `@mcpElicit` does: it stops on an `action` that
  is not `accept`, `decline` or `cancel`, and on an accepted `content`
  that does not fit the fields. The function got whatever the client
  sent.

- Over stdio, the server ends the `subscriptions/listen` that are open
  when its input closes, and leaves: it stayed for as long as one was
  open.

- Over HTTP, the body of a request is read as UTF-8 whatever the locale,
  as a line is over stdio, and so are the text of a file of a skill and
  the instructions of the server: in a C locale, `café` came back as
  `caf<c3><a9>`.

- The client of
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  does not take a request of the server for the response it waits for
  when the two carry the same id: it answers the request, then gets its
  response.

- The client of
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  answers a `ping` of the server with an empty result, and a request it
  does not know with -32601: both got no answer.

- A list of one item in the frontmatter of a `SKILL.md`, such as
  `allowed-tools: [Read]`, is served as a list: `skills/list` and
  `skills/get` sent it as the scalar `"Read"`, which a client that
  compares the frontmatter with the file refuses.

- The roclet stops on two functions with the same name that are a tool,
  a resource or a prompt, as `add_tool("surfaces")` then
  `add_resource("surfaces")` write: the last function defined answered
  for each of them.

- [`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
  installs devtools and rsconnect too, which `dev/03_deploy.R` calls,
  and the error of
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  on a dockerfiler older than 1.0.1 says how to install it:
  `pak::pak("ThinkR-open/dockerfiler")`.

- [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  adds `.Renviron` and `.env` to the `.dockerignore`: the Dockerfile
  copies the folder of the package into the image, and a key kept in one
  of these files stayed in a layer.

- A request whose `params` are not an object gets the -32602 of its
  method: the worker failed on it before the method checked it, and the
  client got “The worker running the tool stopped”, with the R error.

- `resources/read` of the text of a template itself, such as
  `runlog://runs/{year}`, is read as any URI of that template: it got
  -32603, the template being taken for a plain resource.

- An SSE stream carries `X-Accel-Buffering: no`, as the 2026-07-28
  revision asks, so that a proxy such as nginx does not hold its events
  in a buffer.

- The reason of a cancellation is written on stderr on one line, without
  its control characters: a client could write a line of its own in the
  log of the server.

- `tasks/result` adds the ID of the task to the `_meta` a result already
  has, as the one of a tool with `@mcpWidget`: the result went out with
  the `_meta` of the widget alone.

- A number too large for a double, such as `1e999`, is refused as not
  being a number: it reached the tool as `Inf`.
  [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  now tries the largest number a message carries, 1.79769313486231e308:
  the largest double, written with 15 significant digits, is read back
  as infinite.

- A tool with `@mcpWidget` sends its widget only to a client that
  declared the MCP Apps extension: every client got its scripts and
  styles, about 4 MB for a plotly chart.

- The workers no longer have `MORDEW_TOKEN` in their environment:
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  takes it out before it starts them, and puts it back when it ends.

- `GET /mcp` without a session gets 405 with `Allow: POST`, as the
  specification asks of a server that offers no stream there: it got

  400. 

- `notifications/cancelled` leaves a call that runs as a task alone: it
  failed with “attempt to apply non-function”, such a call being stopped
  with `tasks/cancel`.

- A 2026-07-28 request that carries an `Mcp-Session-Id` the server does
  not know is served, the header being ignored as that revision asks: it
  got 404.

- The page of
  [`widget_page()`](https://thinkr-open.github.io/mordew/reference/widget_page.md)
  writes the error in its console when the client refuses its
  `ui/initialize`: it stayed blank without a word.

- [`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md)
  stops on a `min` that is not between 0 and 1, and on results without a
  run: `min = 80` gave “a pass rate of 8000%”, and no result passed in
  silence.

- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md),
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md)
  and
  [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md)
  stop on a `pkg` without `DESCRIPTION`, before they write anything:
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  created `R/` and `tests/` in a folder that was not a package.

- [`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md)
  finds a forbidden call inside a function that is called where it is
  written, such as `(function(y) system(y))(x)`: it only looked at the
  arguments of a call.

- [`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md),
  [`expect_tool_error()`](https://thinkr-open.github.io/mordew/reference/expect_tool_error.md)
  and
  [`expect_structured_output()`](https://thinkr-open.github.io/mordew/reference/expect_structured_output.md)
  fail on a result without text, with their message: they stopped with
  an R error.

- The client of
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  stops the server when `initialize` fails: a server that did not answer
  in time stayed, until R collected the client.

- [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  stops on a field that is not a string, a number, an integer, a boolean
  or choices, the only types an MCP form takes, as `@mcpElicit` does: it
  sent a nested object in the form.

- `@mcpElicit` keeps a default of `NA` or `Inf` out of the form: JSON
  has neither, and the form went out with `null`, or with the string
  `"Inf"` for a number.

- [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  skips the lines of the output of `claude` that are not JSON objects,
  such as an empty line or a warning: it stopped on them with a parse
  error.

- [`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
  with ellmer calls a tool that has a parameter named `tool` or
  `client`: such a parameter hid the variables the call needed, and the
  call failed.

- `use_evals()` creates the `dev/` folder when the package has none, and
  refuses an existing workflow as it refuses an existing script: it
  wrote one of its two files without saying that the other was missing.

- [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md),
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md)
  and
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md)
  refuse the name of a function the package already has, such as
  `run_mcp_server`: they wrote a second function of that name.

- The URI of a file of a skill has its segments percent-encoded, so that
  `my week.md` gives a valid URI, read back to the same file, and a
  `.json`, `.csv` or `.html` file of a skill has its own type, still
  sent as text: each was `text/plain`.

- On Posit Connect, `launch_server()` stops when the package next to
  `_server.yml` does not install: the server started without it, and the
  error that followed said nothing of the installation.

- [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md)
  stops on an argument without a name,
  [`eval_case()`](https://thinkr-open.github.io/mordew/reference/eval_case.md)
  on an answer that is not a
  [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md),
  and
  [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  on a case given without a list: the first was accepted and ignored by
  the comparison, the others stopped with “\$ operator is invalid for
  atomic vectors”.

- The roclet stops on two `@mcpType` for the same parameter, on a
  default value that its own type refuses, and on a resource whose URI
  has no scheme: the three were written to the registry.

- `run_mcp_server(tasks = )` is one less than `workers` by default, and
  at least 1, where it was 8: a task holds its worker until it ends, so
  four tasks held the four workers of an HTTP server and the calls of
  every client waited without an answer. A worker now stays free for the
  calls.

- The rates of
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md),
  `tool_calls`, `completions` and `task_requests`, count the requests of
  each session on their own: one count for the whole server let a
  session that called fast have the calls of the others refused. The
  requests without a session share one count.

- An HTTP server keeps at most 1024 sessions, the one that comes beyond
  ending the session seen least recently, and the last 1000 events of a
  stream: nothing bounded either, so a process that opened sessions, or
  a stream that listened for days, made the memory of the server grow.

- An HTTP server answers 415 to a POST on `/mcp` whose `Content-Type` is
  not `application/json`: a page served on another local port, whose
  `Origin` is local, could send a call as a form does, without the
  browser asking the server first.

- A message that is not a JSON-RPC 2.0 one gets -32600: an object
  without `"jsonrpc": "2.0"`, or with an `id` that is `null`, a boolean,
  an array, an object or a decimal number, was served, and
  [`{}`](https://rdrr.io/r/base/Paren.html) was accepted without an
  answer.

- The stream of a GET of a 2025-11-25 session gets a comment every 15
  seconds, as the streams of 2026-07-28 do, and a session is not idle
  while they go through: a session that only listened was forgotten
  after an hour, and a proxy could close its silent stream. A new GET of
  the session closes the stream of the one before, which stayed open.

- A session that ends, by `DELETE`, after an hour idle or as the least
  recently seen of 1024, has its listening stream closed and its calls
  stopped: a call that waited for an answer of the user stayed pending
  for ever.

- A request that says 2025-11-25 in
  `_meta["io.modelcontextprotocol/protocolVersion"]` is served as a
  2025-11-25 request: it got -32022 with 2025-11-25 among the versions
  supported, so a client that retried as the specification says got the
  same error again.

- An integer argument beyond R’s integer range is refused with “must be
  an integer between -2147483647 and 2147483647”: the error said “must
  be of type integer” of a value that is one.

- The `requestState` of a 2026-07-28 `input_required` result is signed
  with a digest of the arguments of the call and an expiry an hour
  later, as the specification recommends: a state given for one call was
  accepted with other arguments of the same tool, for as long as the key
  lived.

- `@mcpWidget` reads the scripts and stylesheets of a dependency that
  gives them with their attributes, as
  `list(src = "chart.js", defer = NA)`, leaves in a style the
  [`url()`](https://rdrr.io/r/base/connections.html) of a file that is
  not there, and says of a dependency without local files that it has
  none: the two first stopped with “cannot open the connection”, and the
  last sent the widget without its scripts.

- The stdio client of
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  and
  [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  sends `notifications/cancelled` for a request that got no answer in
  time, answers -32601 to a request of the server for a capability it
  did not declare, where it answered as if it had, and
  [`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  asks a server that did not stop with its input to terminate before it
  kills it.

- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  first calls the tool with its arguments as given: for a tool without a
  parameter, or with only booleans, enumerations, arrays or objects, it
  had no value to try, called nothing and passed.

- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
  [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md),
  [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md),
  [`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md)
  and the `expect_*()` say to give `package` when they run outside the
  tests of a package and get none: they stopped with “attempt to use
  zero-length variable name”.

- [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
  stops when the Claude Code session did not load the MCP server of the
  package, with the status the session gives for it: Claude Code skips a
  server that fails and goes on, so a case that expects no tool call
  passed without a server.

- The `type_*()` functions refuse a bound that is not a number, a length
  or a number of items that is not a whole number, a minimum above its
  maximum, and
  [`type_enum()`](https://thinkr-open.github.io/mordew/reference/types.md)
  an empty set of values: each was written to the schema.
  [`content_annotations()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  says that a missing priority is not one, and
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  that `workers` is at least 1 and its other numbers at least 0, where
  both stopped with an error of R or started.

- Four checks more: the text that the model of the client writes for
  `@mcpSample` is checked against the type of its parameter, as the
  answer to a form is; `@mcpCsp` takes origins only, where `*` or a word
  with a `;` went to the page;
  [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
  refuses a URL that carries credentials, as its help asks; the
  signature of a `requestState` is compared in constant time, as the
  token is.

- An `Mcp-Param-*` header that mirrors a number is compared as a number,
  as 2026-07-28 asks: `12.0` was refused for the argument 12. A
  2026-07-28 request whose client capabilities are an array is refused
  as one without them, and an empty line over stdio is skipped, where it
  got a parse error.

- A confirmation message of `@mcpConfirm` is filled in one pass: an
  argument whose value held `{other}` had it replaced by the value of
  `other`. `@mcpVisibility app app` gives `app` once.

- An `@mcpType` expression that fails stops with its function and its
  parameter before the message of R.

- A server whose package has no tool, resource or prompt says so when it
  starts, and to run `devtools::document()`: a package never documented
  served nothing without a word.

- The functions that write or read the package being developed take its
  folder as `mordew_wd`, where they took `pkg`, as golem does with
  `golem_wd`, and default to
  [`get_mordew_wd()`](https://thinkr-open.github.io/mordew/reference/get_mordew_wd.md):
  the `mordew.wd` option, or the working directory. `pkg` was close to
  `package`, the name of an installed package that
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  and
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  take.

## mordew 0.0.0.9053

- The test of the skills of a package compares their folder with forward
  slashes, as
  [`find.package()`](https://rdrr.io/r/base/find.package.html) gives it
  on Windows.

## mordew 0.0.0.9052

- The tags of the page of an MCP App fill its `_meta.ui`, sent in
  `resources/list` and `resources/read`: `@mcpCsp` for the domains it
  may reach, `@mcpPermission` for camera, microphone, geolocation and
  clipboard, `@mcpDomain` and `@mcpBorder`.

- `@mcpWidget <function>` draws the value of a tool as an htmlwidget,
  sent in `_meta["mordew/widget"]` of its result with its scripts and
  styles embedded, for the page of its MCP App.

- [`widget_page()`](https://thinkr-open.github.io/mordew/reference/widget_page.md)
  gives the page that draws the widget of `@mcpWidget`: it talks to the
  client with the protocol of the extension, adds the scripts and styles
  of the widget, draws it and sends its size.

- The skills of `inst/mordew/skills/` are served to 2026-07-28 clients
  with the `io.modelcontextprotocol/skills` extension: `skills/list` and
  `skills/get` give the frontmatter of each skill and the digest and
  size of its files, read with `resources/read` at their `skill://` URI.
  The server stops at start on a skill whose frontmatter is missing or
  wrong, or over 512 files or 16 MiB. `resources/directory/read` lists a
  folder of a skill.

- [`add_skill()`](https://thinkr-open.github.io/mordew/reference/add_skill.md)
  creates the `SKILL.md` of a skill, and `dev/02_dev.R` calls it.
  `mcp_server(skills = )` serves the skills of a folder next to a
  script.

## mordew 0.0.0.9051

- `@mcpApp <ui://uri>` links a tool to the page of its MCP App, in
  `_meta.ui.resourceUri` of its definition; the roclet and
  [`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  stop on a page that is not a resource of the server.

- `@mcpVisibility model`, `app` or both says who may call a tool: the
  model, the page of an MCP App, or both. A client that does not declare
  the `io.modelcontextprotocol/ui` extension gets no tool for the page
  only in `tools/list`, which is then private to the client for
  2026-07-28.

## mordew 0.0.0.9050

- A resource with a `ui://` URI and `@mcpReturns html` is the page of an
  MCP App: it is sent as `text/html;profile=mcp-app` text.

## mordew 0.0.0.9049

- Over HTTP, every answer that is not a stream carries
  `Connection: close`, since the server closes the connection after it.
  Without it, a client could send its next request on that connection
  and read the end of the previous answer, which nanonext writes twice
  after an empty body, as the start of its response.

- The registry written by the roclet keeps `properties` an object for a
  tool whose parameters the user fills all: it was written as
  [`list()`](https://rdrr.io/r/base/list.html), sent as `[]`, an invalid
  `inputSchema`.

- `dev/conformance.R` runs version 0.2.0-alpha.12 of the official MCP
  conformance suite against a test package built from
  `dev/conformance/`: its 72 checks of 2025-11-25 pass.

- `@mcpSample <param> <message>` asks the model of the client for a text
  before the tool runs, with `sampling/createMessage`, and gives it to
  the tool as that parameter; a 2026-07-28 client gets it in
  `inputRequests`, or -32021 without the `sampling` capability.

- A prompt may return a list of `content_*()` blocks, sent as one `user`
  message per block;
  [`expect_prompt()`](https://thinkr-open.github.io/mordew/reference/expect_prompt.md)
  matches the text of every message.

- `type_enum(enum_names = TRUE)` writes the titles in the deprecated
  `enumNames`.

- [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md) asks
  the client while a tool, a resource or a prompt runs, with requests
  made by
  [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md),
  [`input_sample()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  and
  [`input_roots()`](https://thinkr-open.github.io/mordew/reference/ask.md);
  [`can_ask()`](https://thinkr-open.github.io/mordew/reference/ask.md)
  tells whether the client declared what a request needs. A 2026-07-28
  client gets the requests in an `input_required` result, with the
  answers so far in a `requestState` signed with HMAC-SHA256 (the key is
  `MORDEW_STATE_KEY`, or a random one), and -32602 for a `requestState`
  the server did not give; a 2025-11-25 client gets each request, then
  the server runs the function again with the answers.
  [mordew](https://github.com/ThinkR-open/mordew) now imports
  [digest](https://github.com/eddelbuettel/digest).

- The `type_*()` functions are exported, for the fields of
  [`input_form()`](https://thinkr-open.github.io/mordew/reference/ask.md).

- For 2026-07-28: `initialize` gets -32601 and 404, a request with
  `MCP-Protocol-Version: 2026-07-28` and no version in its `_meta` gets
  -32602 rather than -32020, and a resource not found carries its URI in
  `data.uri`, for 2025-11-25 too.

- `dev/conformance.R` passes every scored check of the 2026-07-28
  requirements of the conformance suite, and those of the tasks
  extension.

- A server can be an R script that ends with
  [`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
  which gathers tools, resources and prompts declared in code with
  [`mcp_tool()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
  [`mcp_resource()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md)
  and
  [`mcp_prompt()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md),
  with the roxygen tags of a package written as text.
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  serves the path of such a script over stdio or HTTP, the front and
  each worker sourcing it once, and
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  calls its tools.

- [`mcp_client()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md),
  [`mcp_request()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  and
  [`mcp_close()`](https://thinkr-open.github.io/mordew/reference/mcp_client.md)
  talk to any MCP server over stdio.

- [`trace_context()`](https://thinkr-open.github.io/mordew/reference/trace_context.md)
  gives a function the OpenTelemetry trace context (`traceparent`,
  `tracestate`, `baggage`) its client sent in `_meta`.

- [`expect_conformance()`](https://thinkr-open.github.io/mordew/reference/expect_conformance.md)
  runs scenarios of the official conformance suite against the package.

- `serverInfo` carries the `title`, `description`, `websiteUrl` and
  `icons` of the server, in the answer to `initialize` and
  `server/discover`: from the DESCRIPTION of a package and the
  `@mcpIcon` tags of its `"_PACKAGE"` block, or from the arguments of
  [`mcp_server()`](https://thinkr-open.github.io/mordew/reference/mcp_server.md).

- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
  [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md)
  and
  [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md)
  take `sample`, the text the model of the client writes, and `roots`,
  the URIs of its roots, and answer the requests of
  [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md) and
  `@mcpSample` with them and with `answer`.

- `@mcpSchema list(...)` adds JSON Schema 2020-12 keywords (`$schema`,
  `$defs`, `allOf`, `if`…) to the root of the input schema of a tool.

- `@mcpHeader <param> <Name>` marks a parameter with `x-mcp-header`;
  over HTTP, a 2026-07-28 call whose `Mcp-Param-<Name>` header does not
  match the argument gets 400 and -32020. Base64 header values must be
  strict.

- `dev/conformance.R` passes all the 194 checks of 2026-07-28, pending
  scenarios included.

- A 2026-07-28 task whose tool calls
  [`ask()`](https://thinkr-open.github.io/mordew/reference/ask.md) waits
  in `input_required`, its requests in `tasks/get`, until `tasks/update`
  answers them all, then runs the tool again with the answers; a key
  answered alone leaves the others pending. A 2025-11-25 task that asks
  fails.

## mordew 0.0.0.9048

- Over HTTP, a 2026-07-28 request whose client closed its stream is
  cancelled: the server writes an SSE comment every 15 seconds on an
  open stream of a 2026-07-28 request, and once a write fails, it ends
  the subscription or stops the call, but not a call that runs as a
  task. 2025-11-25 streams are left as they were.

## mordew 0.0.0.9047

- `subscriptions/listen` for 2026-07-28 clients: the server acknowledges
  the resources and the tasks it watches, then sends their updates and
  their status, each with the ID of the subscription in `_meta`. Task
  IDs need the tasks extension (-32021), and a malformed filter gets
  -32602. Over stdio, `notifications/cancelled` ends a subscription;
  over HTTP, its POST gets a stream that stays open. `server/discover`
  declares `resources.subscribe`.

## mordew 0.0.0.9046

- Tasks for 2026-07-28 clients, through the
  `io.modelcontextprotocol/tasks` extension that `server/discover`
  declares: a tool with `@mcpTask` runs as a task for a client that
  declares the extension, and the call answers `resultType: "task"`.
  `tasks/get` gives the result or the error of the tool at the end, a
  tool error counting as `completed`; `tasks/cancel` and `tasks/update`
  answer an empty result. A client without the extension gets -32021 for
  the task requests and for a tool with `@mcpTask required`;
  `tasks/result` and `tasks/list` get -32601.
- A tool that calls
  [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
  during a 2026-07-28 task puts the task in `input_required` with the
  page; `tasks/update` runs the tool again once the user accepts, and
  ends the task with a tool error once the user declines.
- 2026-07-28 `tools/list` leaves out `execution`, and over HTTP the
  `Mcp-Name` of a task request must be its task ID.

## mordew 0.0.0.9045

- Questions to the user for 2026-07-28 clients, through Multi Round-Trip
  Requests: a tool with `@mcpConfirm` or `@mcpElicit` answers
  `resultType: "input_required"` with the form under the key
  `mordew-question`, and runs when the client calls again with the
  answer in `params.inputResponses`.
  [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
  gives a `tools/call`, `prompts/get` or `resources/read` an
  `input_required` result with the page under its ID instead of -32042,
  and an error once the user declined it; a completion that calls it
  gets -32603.
- A 2026-07-28 client that did not declare the elicitation mode a
  request needs gets -32021 with `data.requiredCapabilities`, 400 over
  HTTP, and `inputResponses` that are not an object of results get
  -32602.

## mordew 0.0.0.9044

- Over HTTP, a 2026-07-28 request whose `Mcp-Method` header is missing
  or differs from its method, or, for `tools/call`, `prompts/get` and
  `resources/read`, whose `Mcp-Name` header differs from its name or
  URI, gets 400 and -32020. A `Mcp-Name` sent as `=?base64?…?=` is
  decoded before the comparison.

## mordew 0.0.0.9043

- Caching hints on 2026-07-28 results: `server/discover`, `tools/list`,
  `prompts/list`, `resources/list` and `resources/templates/list` carry
  `ttlMs: 3600000` and `cacheScope: "public"`, since they do not change
  while the server runs; `resources/read` carries `ttlMs: 0` and
  `cacheScope: "private"`.

## mordew 0.0.0.9042

- 2026-07-28 requests, served side by side with 2025-11-25 ones: a
  request that carries
  `_meta["io.modelcontextprotocol/protocolVersion"]` needs no
  `initialize` and no session. `server/discover` returns the supported
  versions, the capabilities and the instructions, and every 2026-07-28
  result carries `resultType: "complete"` and
  `_meta["io.modelcontextprotocol/serverInfo"]`. Another version gets
  -32022, a request without client capabilities -32602, a resource not
  found -32602, and the methods 2026-07-28 removed -32601.
- A 2026-07-28 request gets logs only at the level it sets in
  `_meta["io.modelcontextprotocol/logLevel"]`, and none without one.
- Over HTTP, `MCP-Protocol-Version: 2026-07-28` is accepted. A header
  that differs from the version in `_meta` gets 400 and -32020, another
  version 400 and -32022 with the supported versions, a refused
  2026-07-28 request 400, and an unknown 2026-07-28 method 404.

## mordew 0.0.0.9041

- The progress and the logs of a task go to its session until the task
  ends, on the stream of the GET over HTTP instead of the closed stream
  of the POST that created it, and carry the task ID in
  `_meta["io.modelcontextprotocol/related-task"]`, over stdio too.
- When the worker of a task ends, or stops after `tasks/cancel`, the
  server sends `notifications/tasks/status` to the session that created
  the task, with the task as `tasks/get` shows it.

## mordew 0.0.0.9040

- `notifications/elicitation/complete`: over HTTP, the session keeps the
  ID of each URL elicitation it gets, and a POST of
  `{"elicitationId": "<id>"}` to `/elicitation/complete`, with the token
  if there is one, sends the notification to that session alone, on the
  stream of its GET. The POST gets 200, 404 for an ID no session holds,
  400 without an ID, and 405 for another method than POST.

## mordew 0.0.0.9039

- Resource subscriptions: the server declares `resources.subscribe`, and
  keeps for the stdio connection or the HTTP session the URIs a client
  follows with `resources/subscribe`, until `resources/unsubscribe`.
  `notify_resource_updated(uri)`, called while a function of the package
  runs, sends `notifications/resources/updated` to every session
  subscribed to that URI.
- Over HTTP, a GET on `/mcp` with a session and without `Last-Event-ID`
  opens the SSE stream of the messages the server sends outside an
  answer, instead of 405; without a session, it gets 400. Another method
  than GET, POST and DELETE gets 405 with `Allow: GET, POST, DELETE`.

## mordew 0.0.0.9038

- `tasks/list`: a task belongs to the HTTP session that created it, or
  to the stdio client, and another session gets “Task not found”. The
  server declares `tasks.list` and lists the tasks of the session,
  oldest first, by pages of 100. Without a session, a task is reached by
  its ID alone, and `tasks/list` gets -32603.

## mordew 0.0.0.9037

- `log_message(data, level, logger)` sends a log message to the client
  while a tool, a resource, a prompt or a completion function runs,
  under the name of the package by default. The server declares the
  `logging` capability; the client sets the lowest level it gets with
  `logging/setLevel`, `info` until it does, kept for the stdio
  connection or the HTTP session. At most ten messages per second go out
  for a call.
- The first progress notification of a worker no longer gets lost when
  it goes out before the worker is connected to the front.

## mordew 0.0.0.9036

- Resumable SSE streams over HTTP: in a session, the stream of a POST
  opens with an event that carries only an ID and numbers the events
  after it. After a dropped connection, a GET with `Last-Event-ID` gets
  the events that followed, then the rest of the stream. The server
  keeps a stream until five minutes after its answer, and no longer
  fails on writing to a client that is gone.

## mordew 0.0.0.9035

- Over stdio too, the server hands tool calls, resource reads, prompt
  gets and completions to a pool of mirai workers, as over HTTP: a
  thread reads stdin in the background, so the server keeps reading
  messages while a tool runs, and a tool that stops its R process no
  longer stops the server. `run_mcp_server(workers = )` defaults to 1
  over stdio and 4 over HTTP; `timeout` and `queue` now apply to stdio
  as well, and tasks over stdio hold a worker of the pool.
- The HTTP transport runs on the HTTP server of nanonext instead of
  httpuv, which leaves the dependencies. A body over 1 MiB gets a 400
  from that server, where it got a 413 over 4 MB.
- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  fails on a tool that stops the worker running it.
- Sessions over HTTP: the answer to `initialize` carries an
  `MCP-Session-Id` header, which keeps what the client declared it can
  do; a request with an unknown session gets 404, `DELETE` ends a
  session, and a session idle for an hour is forgotten. A request
  without a session is still served. The answer to a POST becomes an SSE
  stream when the server sends messages before it.
- `report_progress(progress, total, message)` sends a progress
  notification while a tool, a resource, a prompt or a completion
  function runs, when the client asked for the progress of the call: a
  line over stdio, an SSE event over HTTP. Progress must increase; at
  most ten notifications per second go out for a call, and none after
  its answer. Outside a server, the function only checks its arguments.
- Cancellation: `notifications/cancelled` takes a waiting call out of
  the queue, or stops the worker running it, and the request gets no
  answer (an empty SSE stream over HTTP). The server writes the reason
  on stderr, and ignores a cancellation of an unknown or answered
  request, of another client’s request, of a request without session,
  and of a task.
- Elicitation, in form mode: `@mcpConfirm <message>` makes the server
  ask the user before a tool runs, with the arguments of the model in
  the message, and each `@mcpElicit <param>` adds a field the user fills
  instead of the model. The server checks the answer against the form
  and runs the tool with it; a decline, a dismissal, an answer that does
  not fit or a client that cannot ask ends in an `isError` result. A
  cancellation of the call cancels its question, and only the client
  that was asked can answer.
  [`elicit_url()`](https://thinkr-open.github.io/mordew/reference/elicit_url.md)
  ends a call with the -32042 error that sends the user to a web page,
  for what a form must never ask. `call_tool(answer = )` answers the
  questions of a tool in tests.
- Types take the constraints of MCP forms, which also check tool
  arguments: `type_string(format = , min_length = , max_length = )`,
  with the formats `email`, `uri`, `date` and `date-time`;
  `type_enum(titles = )`, a title for each value; and
  `type_array(min_items = , max_items = )`.

## mordew 0.0.0.9034

- Tasks, as the experimental tasks utility of the 2025-11-25
  specification: `@mcpTask optional` lets a client run a tool as a task,
  `@mcpTask required` makes it run only as one (-32601 otherwise). The
  server answers at once with the task, runs the call in a background R
  process, and answers `tasks/get`, `tasks/result`, which waits for the
  end of the task, and `tasks/cancel`. Task IDs come from a
  cryptographically secure generator; a task keeps its result for its
  time to live, at most an hour, and `run_mcp_server(tasks = 8)` caps
  the tasks running at once and `task_requests = 20` the task requests
  per second. Over HTTP, a task holds a worker of the pool until it
  ends. The server declares the `tasks` capability, without
  `tasks/list`.
- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  runs as a task a tool that requires one, or any tool with
  `task = TRUE`.

## mordew 0.0.0.9033

- `run_mcp_server(tool_calls = 10)` runs at most that many tool calls
  per second, over stdio and HTTP, as the tools page of the MCP
  specification asks; the others get an `isError` result asking to retry
  later.
- A list request with a cursor gets -32602: the lists of a mordew server
  come in one page, so a cursor is never one it gave.
- Every text sent to clients loses its terminal colours (ANSI escape
  sequences) and the control characters other than tab and line breaks,
  as the specification asks servers to sanitize tool outputs.
- `@mcpIcon <src> [mimeType=] [sizes=] [theme=]` gives a tool, a
  resource, a resource template or a prompt its icons. The roclet stops
  on a source that is not an http, https or data URI, and on sizes or a
  theme that the specification does not allow.
- `@mcpReturns content`: a tool returns a list of content blocks, made
  by
  [`content_text()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md),
  [`content_image()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md),
  [`content_audio()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md),
  [`content_resource_link()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  and
  [`content_resource()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md),
  each with optional
  [`content_annotations()`](https://thinkr-open.github.io/mordew/reference/content_blocks.md)
  (audience, priority, last change), as the tools page of the
  specification defines them.

## mordew 0.0.0.9032

- Structured output: `@mcpOutput <type_object()>` on a `json` tool
  declares the structure of its result, sent as the tool’s
  `outputSchema`. Each result goes out as `structuredContent` and as
  JSON text, after a check against the schema; a result that does not
  match it is an `isError` result naming the field. The roclet stops on
  an `@mcpOutput` that is not a
  [`type_object()`](https://thinkr-open.github.io/mordew/reference/types.md)
  or on a tool that does not return `json`.
  [`expect_structured_output()`](https://thinkr-open.github.io/mordew/reference/expect_structured_output.md)
  checks the structured content of a tool against its schema, as a
  client does.

## mordew 0.0.0.9031

- Completion: `@mcpComplete <argument> <function>` on a prompt or a
  resource template links an argument, or a variable of the URI, to a
  function of the package that returns suggestions for the text typed so
  far, given the arguments already filled. Clients get them with
  `completion/complete`: the first 100, with their total. The roclet
  stops on an `@mcpComplete` that names no argument; an unknown prompt
  or template gets -32602, a completion function that fails -32603.
- `run_mcp_server(completions = 10)` answers at most that many
  completion requests per second, over stdio and HTTP, as the MCP
  specification asks; the others get a “retry later” error -32603.
- Over HTTP, a resource read, a prompt get or a completion that finds
  the queue full, times out or loses its worker gets a JSON-RPC error
  -32603, instead of a tool result that the client could not read.

## mordew 0.0.0.9030

- [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md)
  reads a resource through
  [mordew](https://github.com/ThinkR-open/mordew)’s MCP client over
  stdio, as
  [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md)
  calls a tool, and returns the result of `resources/read`; an unknown
  URI, or a resource that fails, is an R error.
- [`expect_resource()`](https://thinkr-open.github.io/mordew/reference/expect_resource.md)
  reads a resource with
  [`read_resource()`](https://thinkr-open.github.io/mordew/reference/read_resource.md)
  and expects its text to match a pattern. The test file that
  [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md)
  creates reads the resource with it.
- A resource declares what it returns with `@mcpReturns`, `text` by
  default: a table is sent as `text/markdown` text, JSON as
  `application/json` text, and an image as an `image/png` blob in
  base64.
- A resource whose URI has variables, such as `runlog://runs/{year}`, is
  a resource template, listed by `resources/templates/list`: reading
  `runlog://runs/2024` calls the function with `year = "2024"`, each
  variable taking one segment of the URI. The roclet stops when the
  arguments of a resource are not the variables of its URI, and on a
  variable other than [name](https://github.com/christopherkenny/name).
- Prompts: a function tagged `@mcpPrompt` becomes a prompt that clients
  list with `prompts/list` and get with `prompts/get`, over stdio and
  HTTP. Its arguments, strings, are those of the function, each with an
  `@param`, required when it has no default value; the function returns
  a character vector, sent as one `user` text message. An unknown prompt
  or invalid arguments get -32602, a prompt that fails -32603. The
  roclet writes the prompts in `mordew_prompts`.
- [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md)
  creates a prompt, its text in `inst/mordew/prompts/<name>.md` and its
  test file, which gets the prompt with
  [`expect_prompt()`](https://thinkr-open.github.io/mordew/reference/expect_prompt.md);
  [`get_prompt()`](https://thinkr-open.github.io/mordew/reference/get_prompt.md)
  gets a prompt through
  [mordew](https://github.com/ThinkR-open/mordew)’s MCP client. The
  `dev/02_dev.R` of
  [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  calls
  [`add_prompt()`](https://thinkr-open.github.io/mordew/reference/add_prompt.md).

## mordew 0.0.0.9029

- [`add_resource()`](https://thinkr-open.github.io/mordew/reference/add_resource.md)
  creates the file of a resource and its test file, with the URI
  `<package>://<name>`, as
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  does for a tool; the `dev/02_dev.R` of
  [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  calls it.

## mordew 0.0.0.9028

- Resources: a function tagged `@mcpResource <uri>` becomes a resource
  that clients list with `resources/list` and read with
  `resources/read`, over stdio and HTTP. The registry roclet writes the
  resources in `mordew_resources`, next to `mordew_registry`, and stops
  on a resource without title or description, on an object that is not a
  function, and on two resources with the same URI. A resource is read
  as text, one element of the character vector per line; an unknown URI
  gets the error -32002, and a resource that fails or does not return
  text gets -32603.

## mordew 0.0.0.9027

- [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  needs dockerfiler 1.0.1 or later, which computes the system
  requirements of a package listed in `Remotes`: the `dev/03_deploy.R`
  of
  [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  no longer gives them by hand.

## mordew 0.0.0.9025

- Over HTTP, each tool call gives the workers the libraries of the
  server, [`.libPaths()`](https://rdrr.io/r/base/libPaths.html): on
  Windows, they did not find a package installed in a library added with
  [`.libPaths()`](https://rdrr.io/r/base/libPaths.html).

## mordew 0.0.0.9024

- Over HTTP, the worker pool also reads the method and the id of a
  message by their exact names, for the calls it sends to a worker and
  for its busy and timeout answers
  ([\#9](https://github.com/ThinkR-open/mordew/issues/9)).

## mordew 0.0.0.9023

- A `text` result sends a character vector as one string, one element
  per line: MCP takes a single string
  ([\#1](https://github.com/ThinkR-open/mordew/issues/1)).

- `run_mcp_server(token = NULL)` serves without a token, as `token = ""`
  does ([\#8](https://github.com/ThinkR-open/mordew/issues/8)).

- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  stops on a tool the package does not have, as
  [`expect_tool_schema()`](https://thinkr-open.github.io/mordew/reference/expect_tool_schema.md)
  does, instead of passing without a call
  ([\#7](https://github.com/ThinkR-open/mordew/issues/7)).

- [`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md)
  and
  [`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
  add their line to `.gitignore` and `.Rbuildignore` on a line of its
  own, also when the file does not end with a newline
  ([\#12](https://github.com/ThinkR-open/mordew/issues/12)).

- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  refuses a name that is not a valid package name, and
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  a name that is not syntactic, before writing anything
  ([\#13](https://github.com/ThinkR-open/mordew/issues/13)).

- The server reads the fields of a message, of its `params` and the HTTP
  headers by their exact names: a message with `idx` but no `id` stays a
  notification ([\#9](https://github.com/ThinkR-open/mordew/issues/9)).

- The registry roclet stops on a tool without title, which clients got
  as `"title": null`, and on `@mcpTool` on an object that is not a
  function ([\#14](https://github.com/ThinkR-open/mordew/issues/14)).

- The registry roclet writes non-ASCII characters as `\U{...}` escapes,
  so that a package documented in another language than English passes
  `R CMD check` ([\#4](https://github.com/ThinkR-open/mordew/issues/4)).

- Over HTTP, a path other than `/mcp` and `/health` gets a `404`, and
  another method than `GET` on `/health` a `405`
  ([\#10](https://github.com/ThinkR-open/mordew/issues/10)).

- Over HTTP, a request whose `Content-Length` is over 4 MB gets a `413`
  on its headers, before its body is read
  ([\#11](https://github.com/ThinkR-open/mordew/issues/11)).

- [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  adds `^Dockerfile$` to `.Rbuildignore`
  ([\#5](https://github.com/ThinkR-open/mordew/issues/5)).

- The `DESCRIPTION` of a new package has `Remotes: ThinkR-open/mordew`,
  so that it installs [mordew](https://github.com/ThinkR-open/mordew)
  from GitHub until [mordew](https://github.com/ThinkR-open/mordew) is
  on CRAN ([\#6](https://github.com/ThinkR-open/mordew/issues/6)).

- The Dockerfile of
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  starts the server with `mordew::run_mcp_server("<package>", ...)`, so
  that the container starts whatever arguments the package’s own
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  takes ([\#18](https://github.com/ThinkR-open/mordew/issues/18)).

- [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  needs dockerfiler 1.0.0 or later, whose image build fails when a
  package does not install; with 0.2.5, the image lacked it
  ([\#19](https://github.com/ThinkR-open/mordew/issues/19)).

- `call_tool(client = "inspector")` runs `npx` without Node’s compile
  cache, which left `node-compile-cache` in the temporary directory, and
  a note in `R CMD check`
  ([\#16](https://github.com/ThinkR-open/mordew/issues/16)).

- The `dev/03_deploy.R` of a new package checks the package with
  `devtools::check()`, then writes the Dockerfile with the system
  requirements given by hand, until dockerfiler computes them with
  `Remotes`.

- `call_tool(client = "inspector")` stops on Windows with a message that
  says it is not supported there yet, instead of “Command ‘npx’ not
  found” ([\#15](https://github.com/ThinkR-open/mordew/issues/15)).

- A `table` result escapes `|` in column names, and replaces newlines
  with spaces in column names and cells, so that the Markdown table
  keeps its columns and rows
  ([\#3](https://github.com/ThinkR-open/mordew/issues/3)).

## mordew 0.0.0.9022

- A `table` result keeps one row per row of the data frame when a column
  is named `sep`, `collapse` or `recycle0`, like an argument of
  [`paste()`](https://rdrr.io/r/base/paste.html)
  ([\#2](https://github.com/ThinkR-open/mordew/issues/2)).

## mordew 0.0.0.9018

- [mordew](https://github.com/ThinkR-open/mordew) requires the versions
  of its imports it is tested with: mirai 2.5.1 did not load with the
  nanonext that an install from GitHub pulled.

## mordew 0.0.0.9017

- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  passes under testthat 3.3.

## mordew 0.0.0.9016

- Over HTTP, the origin, the token, the method and the protocol version
  are checked as soon as the headers arrive, before the body is read.
  `GET /health` is answered there too.

## mordew 0.0.0.9015

- [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  writes a Dockerfile from dockerfiler’s `dock_from_desc()`, with a
  non-root user, the port, a health check on `/health` and a start on
  `0.0.0.0`.
- [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  serves on another host than localhost without a token, with a warning
  at start-up, so that a proxy or a gateway can authenticate the
  clients.
- A tool call whose `params` is a scalar, or whose `arguments` is an
  array or a string, gets a `-32602` invalid params error: the tool does
  not run.

## mordew 0.0.0.9014

- [`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
  writes `_server.yml` to serve the package on Posit Connect, which
  authenticates the clients. The `dev/03_deploy.R` of a new package
  deploys it with `rsconnect::deployAPI()`.
- Over HTTP:
  - a tool call that finds every worker busy waits in a bounded queue
    (`queue = 8`), and the timeout counts the run, not the wait;
  - a worker that stops during a tool call is replaced;
  - `GET /health` answers without a token;
  - with a token, from `MORDEW_TOKEN` by default, every other request
    must send `Authorization: Bearer <token>`, or gets a `401`.

## mordew 0.0.0.9013

- `run_mcp_server(transport = "http")` serves the tools over Streamable
  HTTP. Tool calls run in a pool of mirai workers (`workers`), at most
  one per worker, and stop after `timeout` seconds with an `isError`
  result.
- `call_tool(client = "inspector")` makes the call through the MCP
  Inspector
  151. 
- [`check_tools()`](https://thinkr-open.github.io/mordew/reference/check_tools.md)
  looks in the tools for calls that can turn an argument into code.
- [`expect_hostile_safe()`](https://thinkr-open.github.io/mordew/reference/expect_hostile_safe.md)
  calls a tool with the extreme values its schema accepts.
- `run_dev(client = "claude")` gives the command of a Claude Code
  session restricted to the development version of the package.
- With `ANTHROPIC_API_KEY` set, as in CI, the evals leave out the
  developer’s `CLAUDE.md`, memory, hooks and plugins.

## mordew 0.0.0.9012

- Evals measure whether a model calls the right tool with the right
  arguments, through Claude Code:
  - [`tool_call()`](https://thinkr-open.github.io/mordew/reference/tool_call.md)
    describes an expected call, and
    [`partial()`](https://thinkr-open.github.io/mordew/reference/partial.md)
    accepts a value that is part of the expected one, ignoring case;
  - [`eval_case()`](https://thinkr-open.github.io/mordew/reference/eval_case.md)
    describes a question and its accepted answers;
  - [`run_evals()`](https://thinkr-open.github.io/mordew/reference/run_evals.md)
    runs the cases and flags a run that takes more calls than expected
    (`too_many_calls`);
  - [`assert_pass_rate()`](https://thinkr-open.github.io/mordew/reference/assert_pass_rate.md)
    stops when a case fails too often;
  - `use_evals()` sets up `dev/evals.R` and a GitHub Actions workflow
    started by hand.
- When the claude CLI fails, the error shows its stderr and the result
  message of its stream.

## mordew 0.0.0.9006

- Tools of a package with a dot in its name are allowed in the
  restricted Claude Code session.
- [`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md)
  adds the configuration file to `.gitignore`.
- The `dev/02_dev.R` of a new package calls
  [`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md).

## mordew 0.0.0.9005

- [`add_mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/add_mcp_client_config.md)
  writes the Claude Code configuration file of the package.

## mordew 0.0.0.9003

- The restricted Claude Code session also leaves out the Claude in
  Chrome and IDE tools, and denies any call that would ask for
  permission.

## mordew 0.0.0.9000

- First version, implementing MCP 2025-11-25.
- [`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
  creates an MCP server package, with its `dev/` scripts, and
  [`add_tool()`](https://thinkr-open.github.io/mordew/reference/add_tool.md)
  adds a tool and its test.
  [`install_dev_deps()`](https://thinkr-open.github.io/mordew/reference/install_dev_deps.md)
  installs the development dependencies.
- [`registry_roclet()`](https://thinkr-open.github.io/mordew/reference/registry_roclet.md)
  writes the tool registry to `R/mordew_registry.R` from roxygen:
  `@mcpTool`, `@mcpReturns`, `@mcpType` with
  [`type_string()`](https://thinkr-open.github.io/mordew/reference/types.md),
  [`type_integer()`](https://thinkr-open.github.io/mordew/reference/types.md),
  [`type_number()`](https://thinkr-open.github.io/mordew/reference/types.md),
  [`type_boolean()`](https://thinkr-open.github.io/mordew/reference/types.md),
  [`type_enum()`](https://thinkr-open.github.io/mordew/reference/types.md),
  [`type_array()`](https://thinkr-open.github.io/mordew/reference/types.md)
  and
  [`type_object()`](https://thinkr-open.github.io/mordew/reference/types.md),
  `@mcpLimit rows`, and the annotation tags `@mcpReadOnly`,
  `@mcpNonDestructive`, `@mcpIdempotent` and `@mcpClosedWorld`.
  `@mcpType` is checked against the function signature.
- Tool arguments are validated against the schema (unknown and missing
  arguments, types, enums, bounds, patterns, nested arrays and objects),
  then converted to R types.
- Tool results: `text`, `json`, `table` as a Markdown table, and `image`
  for a plot as an 800x600 PNG at 96 dpi. An error, or a value that does
  not match `@mcpReturns`, comes back as an `isError` result.
- [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  serves the tools over stdio.
- [`call_tool()`](https://thinkr-open.github.io/mordew/reference/call_tool.md),
  [`expect_tool_error()`](https://thinkr-open.github.io/mordew/reference/expect_tool_error.md)
  and
  [`expect_tool_schema()`](https://thinkr-open.github.io/mordew/reference/expect_tool_schema.md)
  test the tools with testthat through a stdio client.
- [`run_dev()`](https://thinkr-open.github.io/mordew/reference/run_dev.md)
  chats with the development version through ellmer.
- [`mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/mcp_client_config.md)
  gives the configuration of Claude Code and Claude Desktop.
