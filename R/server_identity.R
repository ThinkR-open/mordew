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
  instructions <- mordew_path(
    package,
    "instructions.md"
  )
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
          instructions[[1]],
          encoding = "UTF-8",
          warn = FALSE
        ),
        collapse = "\n"
      )
    )
  )
  identity$icons <- asNamespace(
    package
  )$mordew_icons
  skill_dir <- mordew_path(
    package,
    "skills"
  )
  if (length(skill_dir) > 0) {
    identity$skills <- read_skills(
      skill_dir[[1]]
    )
    identity$skill_dir <- skill_dir[[1]]
  }
  identity
}

mordew_path <- function(
  package,
  file
) {
  paths <- file.path(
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
    file
  )
  paths[file.exists(
    paths
  )]
}

server_info <- function(
  server
) {
  server[setdiff(
    names(server),
    c(
      "instructions",
      "skills",
      "skill_dir"
    )
  )]
}
