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
  key <- normalizePath(
    package
  )
  if (is.null(the$scripts[[key]])) {
    envir <- new.env(
      parent = globalenv()
    )
    definition <- stdout_to_stderr(
      source(
        package,
        local = envir,
        chdir = TRUE
      )$value
    )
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
    the$scripts[[key]] <- c(
      unclass(
        definition
      ),
      list(
        envir = envir
      )
    )
  }
  the$scripts[[key]]
}

stdout_to_stderr <- function(
  code
) {
  sunk <- sink.number()
  sink(
    stderr()
  )
  on.exit(
    if (sink.number() > sunk) {
      sink()
    }
  )
  code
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
