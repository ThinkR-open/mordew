lines_input <- function(
  lines
) {
  function() {
    line <- if (length(lines) > 0) lines[[1]]
    lines <<- lines[-1]
    promises::promise_resolve(
      line
    )
  }
}
