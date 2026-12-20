#' Check the tools for calls that run code
#'
#' Reads, without running it, the code of every function of the package,
#' tools and the helpers they call, and reports the calls through which an
#' argument of the model could become code: `eval()`, `eval.parent()`,
#' `parse()`, `source()`, `system()`, `shell.exec()` and similar.
#'
#' It only sees direct calls to these functions in the body of a function. A
#' function passed as a value (`lapply(x, eval)`), a call by name
#' (`do.call("system", ...)`), a call in a default argument, or another way
#' to run code (`pipe()`, `glue::glue()`, `rlang::eval_tidy()`,
#' `processx::run()`) goes unnoticed: a clean result is not a proof.
#'
#' @param package Package to check, by default the one being tested.
#'
#' @return One line per function and denied call, such as
#'   `"grep_runs() calls system()"`; none when the code is clean.
#'
#' @examples
#' check_tools(
#'   "mordew"
#' )
#' @export
check_tools <- function(
  package = testthat::testing_package()
) {
  stop_without_package(
    package
  )
  namespace <- asNamespace(
    package
  )
  functions <- Filter(
    is.function,
    mget(
      ls(
        namespace,
        all.names = TRUE
      ),
      envir = namespace
    )
  )
  calls <- lapply(
    functions,
    denied_calls
  )
  paste0(
    rep(
      names(
        calls
      ),
      lengths(
        calls
      )
    ),
    "() calls ",
    unlist(
      calls,
      use.names = FALSE
    ),
    "()",
    recycle0 = TRUE
  )
}
