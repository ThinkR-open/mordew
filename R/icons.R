icons <- function(
  block,
  fun
) {
  tags <- roxygen2::block_get_tags(
    block,
    "mcpIcon"
  )
  if (length(tags) > 0) {
    lapply(
      tags,
      function(tag) {
        icon(
          tag$val,
          fun,
          dirname(
            dirname(
              block$file
            )
          )
        )
      }
    )
  }
}

icon <- function(
  words,
  fun,
  root = "."
) {
  src <- c(
    words,
    ""
  )[[1]]
  file <- file.path(
    root,
    src
  )
  type <- image_types[file_extension(
    src
  )]
  if (nzchar(src) && is_file(file) && !is.na(type)) {
    result <- list(
      src = paste0(
        "data:",
        type,
        ";base64,",
        file_base64(
          file
        )
      ),
      mimeType = unname(
        type
      )
    )
  } else if (grepl("^(https?://|data:)[^[:space:]]+$", src)) {
    result <- list(
      src = src
    )
  } else {
    stop(
      "`",
      fun,
      "`: an icon needs an http, https or data URI, or the path of a file ",
      "of the package, not `",
      src,
      "`."
    )
  }
  for (option in words[-1]) {
    key <- sub(
      "=.*",
      "",
      option
    )
    if (
      !grepl("=", option, fixed = TRUE) ||
        !key %in%
          c(
            "mimeType",
            "sizes",
            "theme"
          )
    ) {
      stop(
        "`",
        fun,
        "`: `@mcpIcon` takes mimeType=, sizes= and theme=, not `",
        option,
        "`",
        if (startsWith(src, "data:")) {
          ": a data URI holds no space, encode it"
        },
        "."
      )
    }
    value <- sub(
      "^[^=]*=",
      "",
      option
    )
    result[[key]] <- switch(
      key,
      mimeType = icon_type(
        value,
        fun
      ),
      sizes = icon_sizes(
        value,
        fun
      ),
      theme = icon_theme(
        value,
        fun
      )
    )
  }
  result
}

icon_sizes <- function(
  value,
  fun
) {
  sizes <- strsplit(
    value,
    ",",
    fixed = TRUE
  )[[1]]
  wrong <- c(
    sizes[!grepl("^([0-9]+x[0-9]+|any)$", sizes)],
    if (length(sizes) == 0) ""
  )
  if (length(wrong) > 0) {
    stop(
      "`",
      fun,
      "`: icon sizes are WxH or any, not `",
      wrong[[1]],
      "`."
    )
  }
  as.list(
    sizes
  )
}

icon_type <- function(
  value,
  fun
) {
  if (!grepl("^image/[A-Za-z0-9.+-]+$", value)) {
    stop(
      "`",
      fun,
      "`: an icon MIME type is an image type, such as image/png, not `",
      value,
      "`."
    )
  }
  value
}

icon_theme <- function(
  value,
  fun
) {
  if (!value %in% c("light", "dark")) {
    stop(
      "`",
      fun,
      "`: an icon theme is light or dark, not `",
      value,
      "`."
    )
  }
  value
}
