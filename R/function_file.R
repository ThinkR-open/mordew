function_file <- function(
  name,
  mordew_wd,
  kind
) {
  package_name(
    mordew_wd
  )
  if (!is_string(name)) {
    stop(
      "`name` must be a string.",
      call. = FALSE
    )
  }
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
  if (
    used_by_r(
      name
    )
  ) {
    stop(
      "`",
      name,
      "` is a name R already uses: the ",
      kind,
      "'s function would hide it."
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
  refuse_existing(
    test_file(
      name,
      mordew_wd,
      kind
    )
  )
  defined <- Filter(
    function(file) {
      name %in%
        defined_names(
          file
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

defined_names <- function(
  file
) {
  calls <- tryCatch(
    parse(
      file,
      keep.source = FALSE
    ),
    error = function(error) {
      expression()
    }
  )
  unlist(
    lapply(
      calls,
      function(call) {
        if (
          is.call(call) &&
            as.character(call[[1]]) %in% c("<-", "=") &&
            is.name(call[[2]])
        ) {
          as.character(
            call[[2]]
          )
        }
      }
    )
  )
}

used_by_r <- function(
  name
) {
  grepl(
    "^[.][.]([.]|[0-9]+)$",
    name
  ) ||
    name %in%
      unlist(
        lapply(
          c(
            "base",
            "stats",
            "utils",
            "graphics",
            "grDevices",
            "methods",
            "datasets"
          ),
          getNamespaceExports
        )
      )
}

test_file <- function(
  name,
  mordew_wd,
  kind
) {
  file.path(
    mordew_wd,
    "tests",
    "testthat",
    paste0(
      "test-",
      kind,
      "_",
      name,
      ".R"
    )
  )
}

keep_existing <- function(
  file,
  overwrite
) {
  if (
    file.exists(
      file
    ) &&
      !overwrite
  ) {
    stop(
      file,
      " already exists. Use `overwrite = TRUE` to replace it."
    )
  }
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

say_created <- function(
  files,
  next_step
) {
  message(
    "Created:\n",
    paste0(
      "  ",
      files,
      "\n",
      collapse = ""
    ),
    "Next: ",
    next_step
  )
}

write_then_check <- function(
  to_write
) {
  paste0(
    "write ",
    to_write,
    ", then run devtools::document() and devtools::test()."
  )
}
