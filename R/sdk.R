#' Write an MCP server in code
#'
#' `mcp_server()` gathers the tools, resources and prompts of a server
#' written in an R script rather than in a package, which
#' [run_mcp_server()] serves when it gets the path of the script. Each of
#' them is a function declared with `mcp_tool()`, `mcp_resource()` or
#' `mcp_prompt()`, with the roxygen tags a package would use, written as
#' text: `@mcpType`, `@mcpReturns`, `@mcpTask`, `@mcpConfirm`... The
#' same checks as the roclet apply, so a declaration that the roclet
#' refuses stops with the same error.
#'
#' @param name The name of the server, of the tool, of the resource or of
#'   the prompt.
#' @param version The version of the server.
#' @param instructions What the server does, and when the model should use
#'   its tools.
#' @param tools,resources,prompts Lists of tools, resources and prompts made
#'   by `mcp_tool()`, `mcp_resource()` and `mcp_prompt()`.
#' @param website_url The website of the server, which clients may show. A
#'   package takes the first `URL` of its DESCRIPTION.
#' @param icons The icons of the server, each written as an `@mcpIcon` tag
#'   without the tag: the URI, then `mimeType=`, `sizes=` and `theme=`. A
#'   package takes them from the `@mcpIcon` tags of the roxygen block that
#'   documents `"_PACKAGE"`.
#' @param skills The folder of the skills of the server, relative to the
#'   script: one folder with a `SKILL.md` per skill. A package serves those
#'   of `inst/mordew/skills/`.
#' @param fun The function that runs the tool, reads the resource or gets the
#'   prompt.
#' @param title,description The title and the description: of the server,
#'   which clients may show, as a package takes them from the `Title` and
#'   `Description` of its DESCRIPTION; of a tool, a resource or a prompt, as
#'   the first lines of its roxygen block.
#' @param params The descriptions of the arguments of `fun`, named, as
#'   `@param` tags.
#' @param tags Other roxygen tags, each a string that starts with `@`.
#' @param uri The URI of the resource, or its URI template.
#'
#' @return `mcp_server()`: a server, for the end of the script.
#'   The others: an entry of the registry.
#' @examples
#' mcp_server(
#'   "runlog",
#'   "0.1.0",
#'   "Answers questions about a running log.",
#'   tools = list(
#'     mcp_tool(
#'       "echo",
#'       function(text) {
#'         text
#'       },
#'       "Echo the text",
#'       "Sends the text back.",
#'       params = c(
#'         text = "Text to send back."
#'       ),
#'       tags = c(
#'         "@mcpType text type_string()",
#'         "@mcpReturns text"
#'       )
#'     )
#'   )
#' )$name
#' @export
mcp_server <- function(
  name,
  version,
  instructions,
  tools = list(),
  resources = list(),
  prompts = list(),
  title = NULL,
  description = NULL,
  website_url = NULL,
  icons = character(),
  skills = NULL
) {
  gather <- function(entries, key, duplicate) {
    gathered <- list()
    for (entry in entries) {
      gathered <- add_entry(
        gathered,
        key(
          entry
        ),
        entry,
        duplicate
      )
    }
    gathered
  }
  registry <- gather(
    tools,
    function(entry) entry$tool$name,
    "Two tools are named"
  )
  resources <- gather(
    resources,
    function(entry) {
      c(
        entry$resource[["uri"]],
        entry$resource[["uriTemplate"]]
      )
    },
    "Two resources have the URI"
  )
  check_app_pages(
    registry,
    resources
  )
  structure(
    list(
      server = Filter(
        Negate(
          is.null
        ),
        list(
          name = name,
          version = version,
          title = title,
          description = description,
          websiteUrl = website_url,
          icons = if (length(icons) > 0) {
            lapply(
              strsplit(
                icons,
                "[[:space:]]+"
              ),
              icon,
              name
            )
          },
          instructions = instructions,
          skills = if (!is.null(skills)) {
            read_skills(
              skills
            )
          },
          skill_dir = if (!is.null(skills)) {
            normalizePath(
              skills
            )
          }
        )
      ),
      registry = registry,
      resources = resources,
      prompts = gather(
        prompts,
        function(entry) entry$prompt$name,
        "Two prompts are named"
      )
    ),
    class = "mordew_server"
  )
}

#' @rdname mcp_server
#' @export
mcp_tool <- function(
  name,
  fun,
  title,
  description,
  params = character(),
  tags = character()
) {
  code_entry(
    tool_entry,
    "@mcpTool",
    name,
    fun,
    title,
    description,
    params,
    tags
  )
}

#' @rdname mcp_server
#' @export
mcp_resource <- function(
  name,
  uri,
  fun,
  title,
  description,
  params = character(),
  tags = character()
) {
  code_entry(
    resource_entry,
    paste(
      "@mcpResource",
      uri
    ),
    name,
    fun,
    title,
    description,
    params,
    tags
  )
}

#' @rdname mcp_server
#' @export
mcp_prompt <- function(
  name,
  fun,
  title,
  description,
  params = character(),
  tags = character()
) {
  code_entry(
    prompt_entry,
    "@mcpPrompt",
    name,
    fun,
    title,
    description,
    params,
    tags
  )
}

code_entry <- function(
  entry,
  kind,
  name,
  fun,
  title,
  description,
  params,
  tags
) {
  if (!is_string(name)) {
    stop(
      "`name` must be a string.",
      call. = FALSE
    )
  }
  if (!is.function(fun)) {
    stop(
      "`fun` must be a function.",
      call. = FALSE
    )
  }
  if (!all(startsWith(tags, "@"))) {
    stop(
      "`tags` must be roxygen tags, each starting with `@`.",
      call. = FALSE
    )
  }
  text <- paste(
    c(
      paste0(
        "#' ",
        gsub(
          "\n",
          "\n#' ",
          c(
            title,
            "",
            description,
            "",
            paste(
              "@param",
              names(params),
              params
            )[length(params) > 0],
            kind,
            tags
          )
        )
      ),
      paste0(
        "`",
        name,
        "` <- function() NULL"
      )
    ),
    collapse = "\n"
  )
  env <- new.env()
  eval(
    parse(
      text = text
    ),
    env
  )
  block <- roxygen2::parse_text(
    text,
    env = env
  )[[1]]
  block$object$value <- fun
  made <- entry(
    block
  )
  made$fun <- fun
  made
}

served <- function(
  package
) {
  if (
    !is_script(
      package
    )
  ) {
    namespace <- asNamespace(
      package
    )
    return(
      list(
        registry = namespace$mordew_registry,
        envir = namespace,
        resources = namespace$mordew_resources,
        prompts = namespace$mordew_prompts
      )
    )
  }
  if (is.null(the$scripts[[package]])) {
    envir <- new.env(
      parent = globalenv()
    )
    definition <- source(
      package,
      local = envir,
      chdir = TRUE
    )$value
    if (
      !inherits(
        definition,
        "mordew_server"
      )
    ) {
      stop(
        "`",
        package,
        "` must end with `mcp_server()`.",
        call. = FALSE
      )
    }
    the$scripts[[package]] <- c(
      unclass(
        definition
      ),
      list(
        envir = envir
      )
    )
  }
  the$scripts[[package]]
}

is_script <- function(
  package
) {
  is_string(
    package
  ) &&
    grepl(
      "[.][Rr]$",
      package
    ) &&
    file.exists(
      package
    )
}
