#' Expect a resource to be read through an MCP client
#'
#' Reads the resource with [read_resource()], and expects its text to match
#' `regexp`. A resource that cannot be read, an unknown URI or a function
#' that fails, is an error.
#'
#' @inheritParams read_resource
#' @param regexp Regular expression the text of the resource must match, or
#'   `NULL`.
#' @param ... Passed to [read_resource()].
#'
#' @return The result of `resources/read`, invisibly.
#'
#' @examples
#' \dontrun{
#' # In the tests of a package made by create_mordew():
#' expect_resource(
#'   "runlog://surfaces",
#'   "trail"
#' )
#' }
#' @export
expect_resource <- function(
  uri,
  regexp = NULL,
  ...
) {
  result <- read_resource(
    uri,
    ...
  )
  texts <- unlist(
    lapply(
      result$contents,
      `[[`,
      "text"
    )
  )
  if (!is.null(regexp) && length(texts) == 0) {
    testthat::expect(
      FALSE,
      paste0(
        "Resource `",
        uri,
        "` has no text to match: its contents are blobs."
      )
    )
  } else {
    expect_text(
      paste(
        texts,
        collapse = "\n"
      ),
      regexp,
      paste0(
        "resource `",
        uri,
        "`"
      )
    )
  }
  invisible(
    result
  )
}

expect_text <- function(
  text,
  regexp,
  what
) {
  check_regexp(
    regexp
  )
  testthat::expect(
    is.null(
      regexp
    ) ||
      isTRUE(
        grepl(
          regexp,
          text
        )
      ),
    paste0(
      "The text of ",
      what,
      " does not match `",
      regexp,
      "`:\n",
      text
    )
  )
}

check_regexp <- function(
  regexp
) {
  if (!is.null(regexp) && !is_string(regexp)) {
    stop(
      "`regexp` must be one string or NULL.",
      call. = FALSE
    )
  }
}
