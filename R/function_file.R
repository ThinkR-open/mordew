function_file <- function(
  name,
  mordew_wd,
  kind
) {
  package_name(
    mordew_wd
  )
  if (
    make.names(
      name
    ) !=
      name
  ) {
    stop(
      "`",
      name,
      "` is not a syntactic name: it becomes the name of the ",
      kind,
      "'s function."
    )
  }
  path <- file.path(
    mordew_wd,
    "R",
    paste0(
      kind,
      "_",
      name,
      ".R"
    )
  )
  refuse_existing(
    path
  )
  defined <- Filter(
    function(file) {
      any(
        startsWith(
          readLines(
            file,
            warn = FALSE
          ),
          paste0(
            name,
            " <- function"
          )
        )
      )
    },
    list.files(
      file.path(
        mordew_wd,
        "R"
      ),
      full.names = TRUE
    )
  )
  if (length(defined) > 0) {
    stop(
      "`",
      name,
      "` is already a function of the package, in ",
      defined[[1]],
      "."
    )
  }
  path
}

refuse_existing <- function(
  path
) {
  if (
    file.exists(
      path
    )
  ) {
    stop(
      path,
      " already exists."
    )
  }
}
