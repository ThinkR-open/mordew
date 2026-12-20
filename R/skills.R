read_skills <- function(
  dir
) {
  skills <- lapply(
    dirname(
      list.files(
        dir,
        pattern = "^SKILL\\.md$",
        recursive = TRUE
      )
    ),
    skill_entry,
    dir = dir
  )
  names(skills) <- vapply(
    skills,
    `[[`,
    "",
    "uri"
  )
  skills
}

skill_entry <- function(
  path,
  dir
) {
  root <- file.path(
    dir,
    path
  )
  files <- list.files(
    root,
    recursive = TRUE
  )
  sizes <- file.size(
    file.path(
      root,
      files
    )
  )
  unreadable <- files[is.na(sizes)]
  if (length(unreadable) > 0) {
    stop_skill(
      path,
      paste0(
        "the file `",
        unreadable[[1]],
        "` cannot be read."
      )
    )
  }
  if (length(files) > 512 || sum(sizes) > 16 * 1024^2) {
    stop_skill(
      path,
      "a skill holds at most 512 files and 16 MiB."
    )
  }
  list(
    uri = skill_uri(
      path,
      "SKILL.md"
    ),
    frontmatter = skill_frontmatter(
      path,
      root
    ),
    resources = Map(
      function(file, size) {
        list(
          uri = skill_uri(
            path,
            file
          ),
          digest = paste0(
            "sha256:",
            digest::digest(
              file = file.path(
                root,
                file
              ),
              algo = "sha256"
            )
          ),
          size = size
        )
      },
      files,
      sizes,
      USE.NAMES = FALSE
    )
  )
}

skill_uri <- function(
  path,
  file
) {
  paste0(
    "skill://",
    uri_path(
      path
    ),
    "/",
    uri_path(
      file
    )
  )
}

uri_path <- function(
  path
) {
  paste(
    vapply(
      strsplit(
        path,
        "/",
        fixed = TRUE
      )[[1]],
      utils::URLencode,
      "",
      reserved = TRUE,
      repeated = TRUE
    ),
    collapse = "/"
  )
}

skill_frontmatter <- function(
  path,
  root
) {
  lines <- readLines(
    file.path(
      root,
      "SKILL.md"
    ),
    warn = FALSE,
    encoding = "UTF-8"
  )
  fences <- which(
    lines == "---"
  )
  if (length(fences) < 2 || fences[1] != 1) {
    stop_skill(
      path,
      "SKILL.md must begin with YAML frontmatter between two `---` lines."
    )
  }
  frontmatter <- tryCatch(
    yaml::yaml.load(
      paste(
        lines[seq_len(fences[2] - 2) + 1],
        collapse = "\n"
      ),
      handlers = c(
        list(
          seq = as.list
        ),
        text_handlers()
      )
    ),
    error = function(error) {
      stop_skill(
        path,
        paste0(
          "its frontmatter is not valid YAML: ",
          conditionMessage(
            error
          )
        )
      )
    }
  )
  if (!is.list(frontmatter)) {
    stop_skill(
      path,
      "its frontmatter must be YAML fields, such as `name:`."
    )
  }
  name <- frontmatter$name
  if (
    !identical(name, basename(path)) ||
      !is_skill_name(name)
  ) {
    stop_skill(
      path,
      "the `name` of a skill is the name of its folder, made of 1 to 64 lowercase letters, digits and single hyphens."
    )
  }
  description <- frontmatter$description
  if (
    !is.character(description) ||
      length(description) != 1 ||
      !nchar(description) %in% 1:1024
  ) {
    stop_skill(
      path,
      "the `description` of a skill is a text of 1 to 1024 characters."
    )
  }
  frontmatter
}

text_handlers <- function() {
  scalars <- c(
    "bool#yes",
    "bool#no",
    "int",
    "int#hex",
    "int#oct",
    "int#base60",
    "float",
    "float#fix",
    "float#exp",
    "float#base60",
    "float#inf",
    "float#neginf",
    "float#nan",
    "null"
  )
  stats::setNames(
    rep(
      list(
        identity
      ),
      length(
        scalars
      )
    ),
    scalars
  )
}

is_skill_name <- function(
  name
) {
  is_string(name) &&
    grepl("^[a-z0-9]+(-[a-z0-9]+)*$", name) &&
    nchar(name) <= 64
}

stop_skill <- function(
  path,
  message
) {
  stop(
    "`skill://",
    path,
    "`: ",
    message,
    call. = FALSE
  )
}

skills_get <- function(
  params,
  skills
) {
  skill <- if (is.character(params[["uri"]])) skills[[params[["uri"]]]]
  if (is.null(skill)) {
    return(
      rpc_error(
        -32602,
        "The server serves no skill at this URI."
      )
    )
  }
  list(
    result = list(
      skill = skill
    )
  )
}

skill_directory <- function(
  params,
  server
) {
  files <- skill_uris(
    server
  )
  dirs <- skill_dirs(
    server
  )
  uri <- params[["uri"]]
  if (!is_string(uri) || !uri %in% dirs) {
    return(
      rpc_error(
        -32602,
        "The server serves no directory at this URI."
      )
    )
  }
  list_result(
    params,
    "resources",
    c(
      lapply(
        Filter(
          function(file) {
            file.exists(
              skill_file(
                file,
                server
              )
            )
          },
          files[dirname(files) == uri]
        ),
        function(file) {
          list(
            uri = file,
            name = basename(
              file
            ),
            mimeType = skill_type(
              skill_file(
                file,
                server
              )
            )
          )
        }
      ),
      lapply(
        dirs[dirname(dirs) == uri],
        function(dir) {
          list(
            uri = dir,
            name = basename(
              dir
            ),
            mimeType = "inode/directory"
          )
        }
      )
    )
  )
}

skill_uris <- function(
  server
) {
  unique(
    unlist(
      lapply(
        server$skills,
        function(skill) {
          vapply(
            skill$resources,
            `[[`,
            "",
            "uri"
          )
        }
      )
    )
  )
}

skill_dirs <- function(
  server
) {
  if (length(server$skills) == 0) {
    return(
      character()
    )
  }
  roots <- dirname(
    names(
      server$skills
    )
  )
  dirs <- unique(
    unlist(
      lapply(
        strsplit(
          skill_uris(
            server
          ),
          "/"
        ),
        function(parts) {
          vapply(
            seq_len(
              length(parts) - 1
            ),
            function(i) {
              paste(
                parts[seq_len(i)],
                collapse = "/"
              )
            },
            ""
          )
        }
      )
    )
  )
  dirs[vapply(
    dirs,
    function(dir) {
      any(
        dir == roots |
          startsWith(
            dir,
            paste0(
              roots,
              "/"
            )
          )
      )
    },
    logical(1)
  )]
}

skill_file <- function(
  uri,
  server
) {
  path <- utils::URLdecode(
    sub(
      "^skill://",
      "",
      uri
    )
  )
  written <- paste0(
    "skill://",
    uri_path(
      path
    )
  )
  if (
    startsWith(uri, "skill://") &&
      written %in%
        skill_uris(
          server
        )
  ) {
    file.path(
      server$skill_dir,
      path
    )
  }
}

skill_contents <- function(
  uri,
  file
) {
  bytes <- skill_bytes(
    file
  )
  list(
    result = list(
      contents = list(
        c(
          list(
            uri = uri,
            mimeType = skill_type(
              file,
              bytes
            )
          ),
          if (
            is_text(
              bytes
            )
          ) {
            list(
              text = utf8_text(
                bytes
              )
            )
          } else {
            list(
              blob = base64(
                bytes
              )
            )
          }
        )
      )
    )
  )
}

skill_type <- function(
  file,
  bytes = skill_bytes(
    file
  )
) {
  if (
    !is_text(
      bytes
    )
  ) {
    return(
      file_type(
        file
      )
    )
  }
  type <- c(
    md = "text/markdown",
    json = "application/json",
    csv = "text/csv",
    html = "text/html",
    svg = "image/svg+xml",
    js = "text/javascript",
    css = "text/css",
    yaml = "application/yaml",
    yml = "application/yaml"
  )[file_extension(
    file
  )]
  if (is.na(type)) "text/plain" else unname(type)
}

is_text <- function(
  bytes
) {
  !any(bytes == 0) &&
    validUTF8(
      rawToChar(
        bytes
      )
    )
}

skill_bytes <- function(
  file
) {
  readBin(
    file,
    "raw",
    file.size(
      file
    )
  )
}
