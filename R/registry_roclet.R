#' Roclet generating the tool registry
#'
#' Turns the `@mcpTool` functions of a package into its tool registry,
#' `mordew_registry`, its `@mcpResource` functions into
#' `mordew_resources`, and its `@mcpPrompt` functions into
#' `mordew_prompts`.
#' Enable it in the package's `DESCRIPTION` with
#' `Roxygen: list(roclets = c("collate", "namespace", "rd", "mordew::registry_roclet"))`.
#'
#' @return A roclet, to name in the `Roxygen` field of `DESCRIPTION`.
#' @examples
#' # In the DESCRIPTION of a package made by create_mordew():
#' # Roxygen: list(markdown = TRUE, roclets = c("collate", "namespace", "rd",
#' #   "mordew::registry_roclet"))
#' class(
#'   registry_roclet()
#' )
#' @export
registry_roclet <- function() {
  roxygen2::roclet(
    "registry"
  )
}

#' @exportS3Method roxygen2::roclet_process
roclet_process.roclet_registry <- function(
  x,
  blocks,
  env,
  base_path
) {
  registry <- list()
  resources <- list()
  prompts <- list()
  server_icons <- NULL
  functions <- character()
  for (block in blocks) {
    check_tags(
      block
    )
    if (identical(block$call, "_PACKAGE")) {
      server_icons <- icons(
        block,
        "The package"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        "mcpTool"
      )
    ) {
      entry <- tool_entry(
        block
      )
      registry <- add_entry(
        registry,
        entry$tool$name,
        entry,
        "Two tools are named"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        "mcpResource"
      )
    ) {
      entry <- resource_entry(
        block
      )
      resources <- add_entry(
        resources,
        entry$resource$uri,
        entry,
        "Two resources have the URI"
      )
    }
    if (
      roxygen2::block_has_tags(
        block,
        "mcpPrompt"
      )
    ) {
      entry <- prompt_entry(
        block
      )
      prompts <- add_entry(
        prompts,
        entry$prompt$name,
        entry,
        "Two prompts are named"
      )
    }
    for (kind in c(
      "mcpTool",
      "mcpResource",
      "mcpPrompt"
    )) {
      if (
        roxygen2::block_has_tags(
          block,
          kind
        )
      ) {
        functions <- add_function(
          functions,
          block$object$alias
        )
      }
    }
  }
  check_app_pages(
    registry,
    resources
  )
  list(
    tools = registry,
    resources = resources,
    prompts = prompts,
    icons = server_icons
  )
}

kind_tags <- list(
  tool = c(
    "mcpTool",
    "mcpReturns",
    "mcpType",
    "mcpSchema",
    "mcpHeader",
    "mcpOutput",
    "mcpTask",
    "mcpLimit",
    "mcpApp",
    "mcpVisibility",
    "mcpWidget",
    "mcpConfirm",
    "mcpElicit",
    "mcpSample",
    "mcpIcon",
    "mcpReadOnly",
    "mcpNonDestructive",
    "mcpIdempotent",
    "mcpClosedWorld"
  ),
  resource = c(
    "mcpResource",
    "mcpReturns",
    "mcpLimit",
    "mcpIcon",
    "mcpComplete",
    "mcpCsp",
    "mcpDomain",
    "mcpPermission",
    "mcpBorder"
  ),
  prompt = c(
    "mcpPrompt",
    "mcpIcon",
    "mcpComplete"
  )
)

single_tags <- c(
  "mcpTool",
  "mcpResource",
  "mcpPrompt",
  "mcpReturns",
  "mcpSample",
  "mcpTask",
  "mcpOutput",
  "mcpLimit",
  "mcpConfirm",
  "mcpApp",
  "mcpVisibility",
  "mcpWidget",
  "mcpDomain",
  "mcpBorder",
  "mcpReadOnly",
  "mcpNonDestructive",
  "mcpIdempotent",
  "mcpClosedWorld"
)

check_tags <- function(
  block
) {
  tags <- Filter(
    function(tag) {
      startsWith(
        tag$tag,
        "mcp"
      )
    },
    block$tags
  )
  names <- vapply(
    tags,
    `[[`,
    "",
    "tag"
  )
  kinds <- names(kind_tags)[
    paste0(
      "mcp",
      c(
        "Tool",
        "Resource",
        "Prompt"
      )
    ) %in%
      names
  ]
  if (length(kinds) == 0) {
    return()
  }
  problem <- function(text) {
    stop(
      "`",
      block$object$alias,
      "`: ",
      text
    )
  }
  for (tag in tags) {
    if (inherits(tag$val, "mordew_unread")) {
      problem(
        paste0(
          "`@",
          tag$tag,
          "` cannot be read: see the warning of roxygen2 above."
        )
      )
    }
    if (!tag$tag %in% unlist(kind_tags[kinds])) {
      problem(
        paste0(
          "`@",
          tag$tag,
          "` does not apply to ",
          paste0(
            "a ",
            kinds,
            collapse = " or "
          ),
          "."
        )
      )
    }
  }
  repeated <- intersect(
    names[duplicated(names)],
    single_tags
  )
  if (length(repeated) > 0) {
    problem(
      paste0(
        "`@",
        repeated[[1]],
        "` is given twice."
      )
    )
  }
}

check_app_pages <- function(
  tools,
  resources
) {
  for (entry in tools) {
    page <- entry$tool[["_meta"]]$ui$resourceUri
    if (!is.null(page) && !page %in% names(resources)) {
      stop(
        "`",
        entry$tool$name,
        "`: the page `",
        page,
        "` of `@mcpApp` is not a resource of the server."
      )
    }
  }
}

add_function <- function(
  functions,
  fun
) {
  if (fun %in% functions) {
    stop(
      "Two functions are named `",
      fun,
      "`: a tool, a resource and a prompt each need their own function."
    )
  }
  c(
    functions,
    fun
  )
}

add_entry <- function(
  entries,
  key,
  entry,
  duplicate
) {
  if (key %in% names(entries)) {
    stop(
      duplicate,
      " `",
      key,
      "`."
    )
  }
  entries[[key]] <- entry
  entries
}

#' @exportS3Method roxygen2::roclet_output
roclet_output.roclet_registry <- function(
  x,
  results,
  base_path,
  ...
) {
  writeLines(
    c(
      "# Generated by mordew: do not edit by hand.",
      "",
      assignment(
        "mordew_registry",
        results$tools
      ),
      "",
      assignment(
        "mordew_resources",
        results$resources
      ),
      "",
      assignment(
        "mordew_prompts",
        results$prompts
      ),
      if (!is.null(results$icons)) {
        c(
          "",
          assignment(
            "mordew_icons",
            results$icons
          )
        )
      }
    ),
    file.path(
      base_path,
      "R",
      "mordew_registry.R"
    )
  )
}
