#' Try the tools with a model
#'
#' Serves the development version of the package's MCP server to a model.
#' With `client = "ellmer"`, connects an ellmer chat to the server and opens
#' the chat. With `client = "claude"`, writes a temporary MCP configuration
#' and gives the command of a Claude Code session restricted to the server.
#' The model sees the tools exactly as any MCP client sends them, and each
#' tool call is shown with its arguments. Changing a tool means restarting
#' `run_dev()`.
#'
#' @param client Client to chat through: `"ellmer"`, or `"claude"` for the
#'   `claude` CLI and its login.
#' @param chat An ellmer chat, such as `ellmer::chat_anthropic()`. The
#'   server's instructions are added to its system prompt.
#' @param ui `"console"` for `ellmer::live_console()`, `"browser"` for
#'   `ellmer::live_browser()`.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#' @param timeout Seconds to wait for each answer of the server.
#'
#' @return The chat, or the `claude` command, invisibly.
#'
#' @examples
#' \dontrun{
#' # In the folder of a package made by create_mordew(), with Claude Code:
#' run_dev(
#'   "claude"
#' )
#' }
#' @export
run_dev <- function(
  client = c(
    "ellmer",
    "claude"
  ),
  chat,
  ui = c(
    "console",
    "browser"
  ),
  mordew_wd = get_mordew_wd(),
  timeout = 90
) {
  client <- match.arg(
    client
  )
  if (client == "claude") {
    return(
      run_claude(
        mordew_wd
      )
    )
  }
  ui <- match.arg(
    ui
  )
  need_package(
    "ellmer",
    "run_dev(\"ellmer\")"
  )
  if (missing(chat)) {
    stop(
      "`chat` is needed with the ellmer client: an ellmer chat, such as ",
      "`ellmer::chat_anthropic()`.",
      call. = FALSE
    )
  }
  connection <- start_server(
    package_name(
      mordew_wd
    ),
    normalizePath(
      mordew_wd
    ),
    timeout
  )
  on.exit(
    client_stop(
      connection
    )
  )
  add_instructions(
    chat,
    connection$server$instructions
  )
  chat$set_tools(
    ellmer_tools(
      connection
    )
  )
  switch(
    ui,
    console = ellmer::live_console(
      chat
    ),
    browser = ellmer::live_browser(
      chat
    )
  )
  invisible(
    chat
  )
}

add_instructions <- function(
  chat,
  instructions
) {
  prompt <- chat$get_system_prompt()
  if (!any(grepl(instructions, prompt, fixed = TRUE))) {
    chat$set_system_prompt(
      c(
        prompt,
        instructions
      )
    )
  }
}

run_claude <- function(
  mordew_wd
) {
  package <- package_name(
    mordew_wd
  )
  config <- tempfile(
    paste0(
      package,
      "-mcp"
    ),
    fileext = ".json"
  )
  write_dev_config(
    mordew_wd,
    config
  )
  command <- command_line(
    c(
      "claude",
      claude_args(
        package,
        config
      )
    )
  )
  message(
    "Run in a terminal:\n",
    command
  )
  invisible(
    command
  )
}

ellmer_tools <- function(
  client
) {
  lapply(
    client_request(
      client,
      "tools/list"
    )$result$tools,
    ellmer_tool,
    client
  )
}

ellmer_tool <- function(
  tool,
  client
) {
  properties <- tool$inputSchema$properties
  arguments <- lapply(
    names(
      properties
    ),
    function(
      name
    ) {
      type <- ellmer::type_from_schema(
        text = json_line(
          properties[[name]]
        )
      )
      type@required <- name %in% tool$inputSchema$required
      type
    }
  )
  names(arguments) <- names(
    properties
  )
  ask_server <- function(
    arguments
  ) {
    result <- request_tool(
      client,
      tool$name,
      Filter(
        Negate(
          is.null
        ),
        arguments
      )
    )
    if (isTRUE(result$isError)) {
      stop(
        tool_text(
          result
        ),
        call. = FALSE
      )
    }
    tool_text(
      result
    )
  }
  call <- function() {
    parent.env(
      environment()
    )$ask_server(
      as.list(
        environment()
      )
    )
  }
  formals(call) <- lapply(
    arguments,
    function(
      type
    ) {
      NULL
    }
  )
  ellmer::tool(
    call,
    tool$description,
    arguments = arguments,
    name = tool$name,
    convert = FALSE
  )
}

tool_text <- function(
  result
) {
  paste(
    vapply(
      result$content,
      function(
        item
      ) {
        unseen <- " which ellmer sends to the model as text only.]"
        switch(
          item$type,
          text = item$text,
          image = paste0(
            "[The tool returned an ",
            item$mimeType,
            " image,",
            unseen
          ),
          audio = paste0(
            "[The tool returned ",
            item$mimeType,
            " audio,",
            unseen
          ),
          resource_link = paste0(
            "[The tool returned a link to the resource ",
            item$uri,
            ".]"
          ),
          resource = if (!is.null(item$resource$text)) {
            item$resource$text
          } else {
            paste0(
              "[The tool returned the resource ",
              item$resource$uri,
              ",",
              unseen
            )
          }
        )
      },
      character(1)
    ),
    collapse = "\n"
  )
}
