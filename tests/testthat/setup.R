withr::local_envvar(
  TMPDIR = withr::local_tempdir(
    .local_envir = teardown_env()
  ),
  .local_envir = teardown_env()
)

# quiet: the tests of the messages call mordew::add_tool()
add_tool <- function(...) {
  suppressMessages(
    mordew::add_tool(
      ...
    )
  )
}

add_resource <- function(...) {
  suppressMessages(
    mordew::add_resource(
      ...
    )
  )
}

add_prompt <- function(...) {
  suppressMessages(
    mordew::add_prompt(
      ...
    )
  )
}

add_skill <- function(...) {
  suppressMessages(
    mordew::add_skill(
      ...
    )
  )
}

add_connect <- function(...) {
  suppressMessages(
    mordew::add_connect(
      ...
    )
  )
}

add_mcp_client_config <- function(...) {
  suppressMessages(
    mordew::add_mcp_client_config(
      ...
    )
  )
}

add_dockerfile <- function(...) {
  suppressMessages(
    mordew::add_dockerfile(
      ...
    )
  )
}
