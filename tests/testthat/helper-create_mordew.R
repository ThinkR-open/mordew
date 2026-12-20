# the tests stay in their folder, and quiet
create_mordew_quietly <- function(
  ...,
  open = FALSE
) {
  suppressMessages(
    mordew::create_mordew(
      ...,
      open = open
    )
  )
}
