# Changelog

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
  - [`use_evals()`](https://thinkr-open.github.io/mordew/reference/use_evals.md)
    sets up `dev/evals.R` and a GitHub Actions workflow started by hand.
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
