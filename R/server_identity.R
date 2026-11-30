server_identity <- function(
  package
) {
  if (
    is_script(
      package
    )
  ) {
    return(
      served(
        package
      )$server
    )
  }
  instructions <- file.path(
    find.package(
      package
    ),
    c(
      "mordew",
      file.path(
        "inst",
        "mordew"
      )
    ),
    "instructions.md"
  )
  instructions <- instructions[file.exists(
    instructions
  )]
  if (length(instructions) == 0) {
    stop(
      "`",
      package,
      "` has no inst/mordew/instructions.md.",
      call. = FALSE
    )
  }
  fields <- utils::packageDescription(
    package,
    fields = c(
      "Version",
      "Title",
      "Description",
      "URL"
    )
  )
  identity <- Filter(
    function(field) !is.na(field),
    list(
      name = package,
      version = fields$Version,
      title = fields$Title,
      description = gsub(
        "\\s+",
        " ",
        fields$Description
      ),
      websiteUrl = strsplit(
        as.character(
          fields$URL
        ),
        "[,[:space:]]+"
      )[[1]][1],
      instructions = paste(
        readLines(
          instructions[[1]]
        ),
        collapse = "\n"
      )
    )
  )
  identity$icons <- asNamespace(
    package
  )$mordew_icons
  identity
}

server_info <- function(
  server
) {
  server[setdiff(
    names(server),
    "instructions"
  )]
}
