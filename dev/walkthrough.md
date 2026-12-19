# Walkthrough

## R/create_mordew.R

### `if (` #1

Checked before anything touches the disk: an invalid name deletes
nothing.

### `unlink(` #1

`unlink()` ignores a missing path, hence no `tryCatch()`. With
`overwrite = TRUE`, the old content is lost, not merged.

### `template <- system.file(` #1

The installed {mordew}, where `inst/` is gone:
`<library>/mordew/mordewexample`. Under `load_all()`, the sources'
`inst/mordewexample/`.

### `file.copy(` #1

The content of the template, not the folder itself.

### `file.rename(` #1

A hidden file in `inst/` is an R CMD check NOTE, and `list.files()`
would not copy it anyway.

### `files <- list.files(` #1

Content only, never file names. Hidden files are skipped:
`.Rbuildignore` and `.github/` are not filled.

## inst/mordewexample/R/run.R

### `mordew::run_mcp_server(` #1

The name, written here by `create_mordew()`, not the namespace: over
HTTP, the workers are other R processes that load the package by name.

## inst/mordewexample/tests/testthat/test-check_tools.R

### `expect_identical(` #1

`check_tools()` never throws: comparing with `character()` fails the
test and prints the calls found. No package name: it defaults to the
package under test.

## R/add_tool.R

### `tool <- function_file(` #1

Every check runs before anything is written: a refused name
leaves no file. Returns R/tool_<name>.R.

### `fill_template(` #1

`mordewtool` is the placeholder written in inst/templates/tool.R
and test-tool.R.

## R/expect_tool_schema.R

### `schema <- jsonlite::prettify(` #1

Pretty-printed: a changed snapshot shows one field per line in the
review.

### `if (!nzchar(package)) {` #1

testing_package() reads TESTTHAT_PKG, set only while testthat runs
the tests of a package: in the console, it gives "".

### `definition <- asNamespace(` #1

`$tool` is what tools/list sends the client; the rest of the entry
(fun, returns...) stays on the server.

### `if (is.null(definition)) {` #1

A misspelt tool name gives NULL: without this, the snapshot would
hold nothing instead of failing.

## R/fill_template.R

### `dir.create(` #1

For a package that has no tests/testthat/ yet. When the folder
exists, dir.create() only warns: the warning is turned off.

## R/front.R

### `if (` #1

A message, not an error: the server starts anyway, serving
nothing.

### `server <- server_identity(` #1

What initialize sends: serverInfo and instructions. Plus the
skills.

### `pool <- new_pool(` #1

The pool counts the workers, the busy ones and the waiting calls.

### `new_task_store(` #1

The store only gets start() and wait(): it never sees the pool,
so its tests give it a fake start().

## R/function_file.R

### `package_name(` #1

Called only for its error, when `mordew_wd` has no DESCRIPTION: the
name it returns is not used.

### `if (` #1

make.names() also rewrites reserved words (`if` gives `if.`):
they are refused too.

### `defined <- Filter(` #1

The file check misses a function of the same name in another
file. R loads R/ in alphabetical order: the last definition
silently replaces the other one, no error.

## R/mcp_client_config.R

### `description <- file.path(` #1

The name comes from DESCRIPTION, never from the folder, which may
be named otherwise.

## R/rate_limit.R

### `tasks <- new_rate_limit(` #1

One count for the four tasks/ methods: the tasks page of the spec
limits task operations together.

### `list(` #1

The spec asks to limit completions (completion page) and tool calls
(tools page). A method missing here is never limited.

### `limit <- new.env(` #1

Per session: `times` holds the requests of the last second, each
named by its session.

## R/run_mcp_server.R

### `least <- c(` #1

workers starts at 1: without a worker, no call would ever run.

### `if (` #2

A script server (the SDK API, sdk.R): absolute, since the front and
each worker source it from its folder.

### `force(` #1

The token is read before MORDEW_TOKEN is unset: the workers,
started next, inherit an environment without it, so a tool cannot
read the token.

### `front <- package_front(` #1

The front answers initialize, ping and the lists itself, and hands
the other requests to the workers (vignettes/deployment.Rmd).

## R/served.R

### `namespace <- asNamespace(` #1

`envir` is where the tools' functions are looked up: the
namespace here, the script's environment below.

### `definition <- source(` #1

Sourced once per process, in its own environment: its objects
stay out of the global environment, and its tools find them
there. chdir: its relative paths start from its folder.

### `the$scripts[[package]]` #1

Cached in `the`, an environment of the {mordew} namespace: the
next call of the same process does not source the script again.

## R/server_identity.R

### `return(` #1

A script gives its identity to mcp_server(); a package takes it
from DESCRIPTION and inst/mordew/.

### `instructions <- mordew_path(` #1

Sent as `instructions` in the initialize result: what the server
does, which the client may give the model.

### `fields <- utils::packageDescription(` #1

The serverInfo of the initialize result: name, version, title,
description, websiteUrl.

### `identity <- Filter(` #1

Filter() drops the fields DESCRIPTION lacks (NA), such as URL.

### `skill_dir <- mordew_path(` #1

Optional, unlike instructions.md: served by skills/list and
skills/get.

### `paths <- file.path(` #1

Installed, inst/ is gone: <library>/<pkg>/mordew. From the sources
(load_all), find.package() gives the source folder: inst/mordew.

## R/skills.R

### `skills <- lapply(` #1

One folder per skill, found by its SKILL.md, at any depth.

### `names(skills) <- vapply(` #1

Keyed by URI: skills/get looks a skill up by it.

## R/start_server.R

### `!dir.exists(` #1

Meta/ exists only in an installed package: without it, this is the
source folder of load_all().

## R/tasks.R

### `list2env(` #1

A task: the client gets a task id at once, then polls tasks/get
and fetches tasks/result.

### `start = start,` #1

How to launch a task.

### `wait = wait,` #1

How to know a task has ended.

### `running = running,` #1

How many run at once: the front gives `tasks`, workers - 1.

### `max_ttl <- 3600000` #1

The longest time to live a client may ask, in ms: 1 h.

## R/workers.R

### `share_libpaths()` #1

The workers are new R processes: they inherit the front's
environment variables, not its .libPaths(). R_LIBS carries them,
also to a worker that replaces a stopped one.

### `mirai::daemons(` #1

With the dispatcher, everywhere() is a sync point: no call reaches
a worker before it has run on all of them.

### `mirai::everywhere(` #1

A worker knows nothing of the front: `served` and `package` are
sent along with the expression.

### `mirai::everywhere(` #2

[] waits for every worker: the server serves only once the
package is loaded everywhere.

### `path <- find.package(` #1

Loaded namespaces come first: under load_all(), this is the source
folder.

### `if (` #1

From the sources, as with run_dev(): the workers load_all() them
too.

### `pool$in_flight <- pool$in_flight + 1` #2

Counts the worker as busy, task or call alike: the calls then wait
in the queue instead of piling onto it.

### `call$open()` #3

No queue and no timeout (NULL): the task store needs a mirai at
once, and a task ends with its time to live.

### `call$running <- promises::finally(` #1

The worker stays held until the task ends, then goes to the first
waiting call.
