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
          fun
        )
      }
    )
  }
}

icon <- function(
  words,
  fun
) {
  if (!grepl("^(https?|data):", words[[1]])) {
    stop(
      "`",
      fun,
      "`: an icon needs an http, https or data URI, not `",
      words[[1]],
      "`."
    )
  }
  result <- list(
    src = words[[1]]
  )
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
        "`."
      )
    }
    value <- sub(
      "^[^=]*=",
      "",
      option
    )
    result[[key]] <- switch(
      key,
      mimeType = value,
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
  wrong <- sizes[!grepl("^([0-9]+x[0-9]+|any)$", sizes)]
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
