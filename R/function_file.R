function_file <- function(
  name,
  pkg,
  kind
) {
  package_name(
    pkg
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
    pkg,
    "R",
    paste0(
      kind,
      "_",
      name,
      ".R"
    )
  )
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
        pkg,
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
