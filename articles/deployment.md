# Deployment

## Runtime and process model

- **The server owns its process.**
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  blocks the R process that calls it: it is meant to be the main loop of
  a dedicated process, never something run inside another app.
- **Transports.** With stdio, each desktop client spawns its own R
  process: one user, no auth. With HTTP, one shared server serves many
  users, so it needs authentication and a concurrency strategy.
- **Concurrency.** R is single-threaded: a server that runs tools in its
  own process runs one call at a time. **Asynchronous execution is a
  hard requirement for production**: a server that blocks on every call
  cannot serve several users. Over both transports, the front only reads
  messages and answers `initialize`, `ping` and the lists; tool calls,
  resource reads, prompt gets and completions run in a pool of mirai
  workers, one R process each, 1 over stdio and 4 over HTTP by default.
  Over stdio, a thread of nanonext reads stdin in the background, so the
  front keeps reading while a tool runs. When stdin closes, the server
  answers the calls that run, ends those that wait for an answer of the
  client, which can no longer come, then stops. See [Scaling an HTTP
  deployment](https://thinkr-open.github.io/mordew/articles/deployment.html#scaling-an-http-deployment).
- **State.** Tools must be stateless, so that any process can answer any
  call.

## Targets

| Target | Transport | How |
|----|----|----|
| Local, desktop client | stdio | `Rscript --no-init-file -e "pkg::run_mcp_server()"`, snippet from [`mcp_client_config()`](https://thinkr-open.github.io/mordew/reference/mcp_client_config.md) |
| Docker | HTTP | [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md), built on [dockerfiler](https://github.com/ThinkR-open/dockerfiler) as in golem |
| Posit Connect | HTTP | [`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md) writes `_server.yml` with `engine: mordew`; `rsconnect::deployAPI(".", contentCategory = "mcp")` |

## Posit Connect

Connect serves [mordew](https://github.com/ThinkR-open/mordew) packages
through plumber2’s `_server.yml` standard, as it serves mcptools: the
file’s first line names the engine package, and Connect calls that
package’s `launch_server(settings, host, port)`, which serves until the
process stops.
[`add_connect()`](https://thinkr-open.github.io/mordew/reference/add_connect.md)
writes `_server.yml` with `engine: mordew` at the package root and keeps
it out of the build; like
[`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md),
it keeps a file that is already there unless `overwrite = TRUE`.
`mordew:::launch_server()` installs the deployed package into a library
of the session’s temporary directory, which it adds to the library paths
while it serves, then serves it over HTTP on the host and port Connect
gives, with its worker pool:

``` r

mordew::add_connect()
rsconnect::deployAPI(
  ".",
  contentCategory = "mcp"
)
```

``` bash
claude mcp add --transport http runlog https://connect.example.com/content/<guid>/mcp \
  --header "Authorization: Key <Connect API key>"
```

Connect authenticates the clients itself, with its API keys, and strips
the `Authorization` header before the request reaches the server: the
server runs without a token there, so a content that Connect opens to
anyone, without a login, is served to anyone. Checked on Connect
2026.06.1 with a [mordew](https://github.com/ThinkR-open/mordew)
package: `initialize`, `tools/list` and `tools/call` over `/mcp`.
rsconnect 1.6.0 creates the content, then fails to upload the bundle
with a 404; 1.12.0 deploys it. Until
[mordew](https://github.com/ThinkR-open/mordew) is on CRAN, Connect
installs it from GitHub, which takes the `Remotes: ThinkR-open/mordew`
that
[`create_mordew()`](https://thinkr-open.github.io/mordew/reference/create_mordew.md)
writes in the package’s `DESCRIPTION`, and
[mordew](https://github.com/ThinkR-open/mordew) installed from GitHub
(`pak::pak("ThinkR-open/mordew")`) where you deploy: rsconnect records
each dependency as it is installed there.

## When a single process is enough

- **stdio**: never needs scaling. Each client spawns its own R process.
- **HTTP for one user, or with fast tools and little traffic**: one
  process is enough, as long as calls stay well under the timeouts.

Everything else, meaning several users at the same time or tools that
take seconds, needs asynchronous execution.

## Scaling an HTTP deployment

Because a process that runs tools itself runs one call at a time, there
are two ways to serve concurrent calls.

**A. Replicas behind a load balancer.** N identical R processes or
containers, behind nginx, Traefik or a Kubernetes Service. It works as
long as the HTTP transport stays stateless. The cost is memory: each
replica loads its own copy of the data. The replicas share the key that
signs the `requestState` of
[`ask()`](https://thinkr-open.github.io/mordew/articles/interaction.html#asking-the-client-while-the-function-runs)
in `MORDEW_STATE_KEY`, so that a retry may reach any of them.

``` mermaid

flowchart LR
  C["MCP clients"] --> LB["Load balancer
TLS, auth, least connections"]
  LB --> R1["R process 1
run_mcp_server()"]
  LB --> R2["R process 2
run_mcp_server()"]
  LB --> R3["R process N
run_mcp_server()"]
```

**B. One asynchronous front, a pool of workers.** A single HTTP process
whose handler returns a promise instead of blocking, while tools run in
a pool of mirai daemons. The front keeps accepting requests while tools
compute; data can be loaded once per worker; there is a single container
to deploy.

``` mermaid

flowchart LR
  C["MCP clients"] --> P["Reverse proxy
TLS, auth"]
  P --> F["Async HTTP front
nanonext handler answers a promise"]
  F --> W1["mirai worker 1"]
  F --> W2["mirai worker 2"]
  F --> W3["mirai worker N"]
```

**A + B.** Several replicas, each with its own worker pool, for large
deployments.

`run_mcp_server(transport = "http")` implements B with the HTTP server
of nanonext and mirai, and stdio runs on the same front. The front
answers `initialize`, `ping` and the lists itself, so that they never
wait behind a tool, and hands each `tools/call`, `resources/read`,
`prompts/get` and `completion/complete` to a worker, answering with a
promise. The workers load the package before the server serves. At most
one call runs per worker; the others wait in a bounded queue held by the
front, which hands a call to mirai only when a worker is free, so that
mirai’s timeout counts the run time and not the wait. A call that finds
the queue full gets a “busy, retry later” error at once; a call that
times out, or whose worker stops, gets an error too: an `isError` result
for a tool call, which the model reads, and a JSON-RPC error -32603 for
the others. A call that times out keeps its place until a worker is free
again, so that code slow to stop, such as a
[`system()`](https://rdrr.io/r/base/system.html) call, holds back the
next calls in the queue instead of eating into their timeout.

``` mermaid

flowchart LR
  CS["Client over stdio
stdin and stdout"] --> F["Front
the main R process"]
  CH["Client over HTTP
host and port"] --> F
  F --> A["Answered by the front
initialize, ping, the lists"]
  F -- "tools/call, resources/read,
prompts/get, completion/complete" --> Q["Bounded queue
full: busy, retry later"]
  Q --> W1["Worker 1"]
  Q --> W2["Worker 2"]
  Q --> W3["Worker N"]
```

A worker that stops, killed or crashed during a call or a task, is
replaced at once: the replacement takes the front’s library paths
through `R_LIBS` and loads the package on its first call. The server
sets `R_LIBS` for its workers while it runs, and puts it back as it was
when it stops.

Not handled yet: a worker that ignores the interrupt at its timeout
(compiled code), and per-tool limits.

## Load balancer checklist

- **Algorithm**: least connections rather than round-robin, because call
  durations vary widely and each process (or worker) runs one call at a
  time.
- **Health check**: on `GET /health`, which
  [mordew](https://github.com/ThinkR-open/mordew)’s front answers.
- **Timeouts**: align the proxy timeouts with the longest tool. nginx’s
  `proxy_read_timeout` defaults to 60 seconds; a longer tool ends in a
  504.
- **Origin**: the proxy must forward the original `Origin` header, so
  that the server can check it.
- **Authentication and TLS**: at the proxy (OAuth or OIDC).
- **Sticky sessions on the `MCP-Session-Id` header**: a replica keeps
  the sessions it opened, and answers 404 to the others, which makes the
  client open a new one. Tools must still keep no state in memory.
- **Routing by the name of the replica**: give each replica a name, in
  `MORDEW_REPLICA` or `run_mcp_server(replica = )`. Its identifiers then
  start with it, as in `replica1.<random>`, and the proxy sends a
  request to the replica named before the dot:
  - for a session, in the `MCP-Session-Id` header;
  - for a task, in the `Mcp-Name` header of `tasks/get`, `tasks/update`
    and `tasks/cancel`, which a client of revision 2026-07-28 sends
    without a session;
  - for the POST to
    [`/elicitation/complete`](https://thinkr-open.github.io/mordew/articles/interaction.html#asking-the-user),
    in the `Mcp-Name` header, where the page copies the `elicitationId`.
    The header is a convention of
    [mordew](https://github.com/ThinkR-open/mordew), not of the
    specification.

## What replicas do not share

Each replica keeps these in its own memory:

- **Sessions and tasks**: the routing above reaches the right replica.
- **Resource notifications**: they only reach the clients connected to
  the replica that ran the tool.
- **`subscriptions/listen`**: no header says which replica holds the
  tasks it asks for. The replica that receives it leaves out of its
  acknowledgement the tasks it does not hold.

## Containers

[`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
builds on [dockerfiler](https://github.com/ThinkR-open/dockerfiler)’s
`dock_from_desc()`, the same way golem does: it installs the package’s
dependencies, then the package, and adds what a server needs:

- a non-root user, `mordew`
- the port, 8080 by default
- a health check that reads `GET /health` with base R, so the image
  needs no curl
- a start on `0.0.0.0` through
  [`mordew::run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md),
  whatever the package’s own
  [`run_mcp_server()`](https://thinkr-open.github.io/mordew/reference/run_mcp_server.md)
  takes, with the token of `MORDEW_TOKEN`; without one, for instance
  behind a proxy that authenticates, it warns at start-up

What it adds for `runlog`, after the lines from dockerfiler:

``` dockerfile
RUN useradd --create-home mordew
USER mordew
EXPOSE 8080
HEALTHCHECK CMD Rscript -e 'readLines("http://127.0.0.1:8080/health", warn = FALSE)'
CMD ["Rscript", "-e", "mordew::run_mcp_server('runlog', transport = 'http', host = '0.0.0.0', port = 8080)"]
```

``` bash
docker build -t runlog .
docker run -e MORDEW_TOKEN=... -p 8080:8080 runlog
```

Three things to know:

- **[mordew](https://github.com/ThinkR-open/mordew) is installed from
  GitHub**, since it is not on CRAN yet: where dockerfiler writes
  `remotes::install_version("mordew", ...)`, for a
  [mordew](https://github.com/ThinkR-open/mordew) installed from a
  folder,
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  writes `remotes::install_github("ThinkR-open/mordew")` in its place.
- **[`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  needs dockerfiler 1.0.1 or later**. It computes the system
  requirements with pak, [mordew](https://github.com/ThinkR-open/mordew)
  from `Remotes` included, and runs every install with
  `options(warn = 2)`, so a failed install fails the build.
- **The package’s `Suggests` are installed too**, though a server does
  not need them: `pkgload` pulls `fs`, which needs `libuv1-dev`.

## Container checklist

- **Bind to `0.0.0.0`.** A server listening on `127.0.0.1` is
  unreachable from outside the container.
- **Non-root user**, read-only root file system, only temporary
  directories writable.
- **Health check** on a dedicated endpoint (see the load balancer
  checklist).
- **Secrets and model API keys** come from environment variables or a
  secret store, never baked into the image:
  [`add_dockerfile()`](https://thinkr-open.github.io/mordew/reference/add_dockerfile.md)
  puts `.Renviron` and `.env` in the `.dockerignore`.
- **Configuration** through environment variables: `MORDEW_TOKEN` and
  `MORDEW_REPLICA`.
- **stdout is reserved for the protocol in stdio mode.** What a tool
  writes to stdout, or a process it starts, goes nowhere: the workers
  run with their stdout discarded. Anything written to stdout before the
  server starts (a `.Rprofile`, a noisy `.onLoad()`) still corrupts the
  JSON-RPC stream; logs go to stderr or to a file.
- **Pinned versions**: R version, `renv.lock`, base image digest.
- **Resource limits** (CPU, memory) per container, sized to the worker
  pool.
- **Restricted network egress**, as described in the security model.
