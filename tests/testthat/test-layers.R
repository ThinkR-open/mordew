files_in_cycles <- function(
  files
) {
  defined <- lapply(
    files,
    function(file) {
      envir <- new.env(
        parent = asNamespace(
          "mordew"
        )
      )
      sys.source(
        file,
        envir
      )
      as.list(
        envir
      )
    }
  )
  names(defined) <- basename(
    files
  )
  used <- lapply(
    defined,
    function(objects) {
      unlist(
        lapply(
          Filter(
            is.function,
            objects
          ),
          codetools::findGlobals
        )
      )
    }
  )
  calls <- sapply(
    defined,
    function(objects) {
      sapply(
        used,
        function(globals) {
          any(
            names(objects) %in% globals
          )
        }
      )
    }
  )
  diag(calls) <- FALSE
  repeat {
    inside <- rowSums(calls) > 0 & colSums(calls) > 0
    if (all(inside)) {
      return(
        as.character(
          rownames(calls)
        )
      )
    }
    calls <- calls[inside, inside, drop = FALSE]
  }
}

test_that("the files of R/ call each other in one direction only", {
  skip_if_not_installed(
    "codetools"
  )
  sources <- list.files(
    test_path(
      "../../R"
    ),
    pattern = "[.]R$",
    full.names = TRUE
  )
  skip_if(
    length(sources) == 0,
    "the sources of R/ are not there"
  )

  expect_identical(
    files_in_cycles(
      sources
    ),
    character()
  )
})
