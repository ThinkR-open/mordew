#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpTool <- function(
  x
) {
  x$val <- trimws(
    x$raw
  )
  x
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpResource <- function(
  x
) {
  readable(
    roxygen2::tag_value(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpApp <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpVisibility <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpCsp <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpPermission <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpDomain <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpBorder <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpWidget <- roxy_tag_parse.roxy_tag_mcpResource

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpReturns <- function(
  x
) {
  readable(
    roxygen2::tag_name(
      x
    ),
    x
  )
}

parse_toggle <- function(
  x
) {
  readable(
    roxygen2::tag_toggle(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpPrompt <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpReadOnly <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpNonDestructive <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpIdempotent <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpClosedWorld <- parse_toggle

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpLimit <- function(
  x
) {
  readable(
    roxygen2::tag_words(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpTask <- function(
  x
) {
  readable(
    roxygen2::tag_value(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpIcon <- function(
  x
) {
  readable(
    roxygen2::tag_words(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpOutput <- function(
  x
) {
  readable(
    roxygen2::tag_value(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpComplete <- function(
  x
) {
  readable(
    roxygen2::tag_words(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpElicit <- function(
  x
) {
  readable(
    roxygen2::tag_name(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpConfirm <- function(
  x
) {
  readable(
    roxygen2::tag_value(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpSample <- function(
  x
) {
  readable(
    roxygen2::tag_two_part(
      x,
      "a parameter",
      "a message",
      markdown = FALSE
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpHeader <- function(
  x
) {
  readable(
    roxygen2::tag_two_part(
      x,
      "a parameter",
      "a header name",
      markdown = FALSE
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpSchema <- function(
  x
) {
  readable(
    roxygen2::tag_value(
      x
    ),
    x
  )
}

#' @exportS3Method roxygen2::roxy_tag_parse
roxy_tag_parse.roxy_tag_mcpType <- function(
  x
) {
  readable(
    roxygen2::tag_two_part(
      x,
      "a parameter",
      "a type",
      markdown = FALSE
    ),
    x
  )
}

readable <- function(
  parsed,
  x
) {
  if (is.null(parsed)) {
    x$val <- structure(
      list(),
      class = "mordew_unread"
    )
    return(
      x
    )
  }
  parsed
}
