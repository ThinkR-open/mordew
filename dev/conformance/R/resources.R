#' Static text
#'
#' A static text resource for testing.
#'
#' @mcpResource test://static-text
static_text <- function() {
  "This is the content of the static text resource."
}

#' Static binary
#'
#' A static binary resource (image) for testing.
#'
#' @mcpResource test://static-binary
#' @mcpReturns image
static_binary <- function() {
  grDevices::pdf(
    NULL
  )
  on.exit(
    grDevices::dev.off()
  )
  grDevices::dev.control(
    "enable"
  )
  graphics::plot.new()
  grDevices::recordPlot()
}

#' Template
#'
#' A resource template with parameter substitution.
#'
#' @param id The ID in the URI.
#' @mcpResource test://template/{id}/data
#' @mcpReturns json
template <- function(
  id
) {
  list(
    id = id,
    templateTest = TRUE,
    data = paste(
      "Data for ID:",
      id
    )
  )
}

#' Watched resource
#'
#' A resource that clients subscribe to.
#'
#' @mcpResource test://watched-resource
watched_resource <- function() {
  "Watched resource content"
}
