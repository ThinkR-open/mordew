need_package <- function(
  package,
  user
) {
  if (
    !requireNamespace(
      package,
      quietly = TRUE
    )
  ) {
    stop(
      user,
      " needs the package ",
      package,
      ": install it with `install.packages(\"",
      package,
      "\")`.",
      call. = FALSE
    )
  }
}
