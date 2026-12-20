block_fun <- function(
  block,
  kind
) {
  fun <- block$object$alias
  if (is.null(fun)) {
    stop(
      "The block at ",
      basename(
        block$file
      ),
      ":",
      block$line,
      " documents no function: only a function can be a ",
      kind,
      "."
    )
  }
  if (
    !is.function(
      block$object$value
    )
  ) {
    stop(
      "`",
      fun,
      "` is not a function: only a function can be a ",
      kind,
      "."
    )
  }
  reserved <- intersect(
    names(
      formals(
        block$object$value
      )
    ),
    c(
      "...",
      ".required",
      ".description"
    )
  )
  if (length(reserved) > 0) {
    stop(
      "`",
      fun,
      "`: a ",
      kind,
      " cannot take a parameter named `",
      reserved[[1]],
      "`."
    )
  }
  fun
}

required_tag <- function(
  block,
  fun,
  tag,
  reason
) {
  value <- roxygen2::block_get_tag(
    block,
    tag
  )$raw
  if (is.null(value)) {
    stop(
      "`",
      fun,
      "` has no ",
      tag,
      ": ",
      reason
    )
  }
  value <- trimws(
    value
  )
  text <- gsub("\\s+", " ", value)
  if (text %in% template_texts) {
    stop(
      "`",
      fun,
      "`: write its ",
      tag,
      ", which clients show: \"",
      text,
      "\" is the text of the template."
    )
  }
  value
}

template_texts <- c(
  "Title of the tool",
  "What the tool does, when to use it and when not to, with units and formats.",
  "Title of the resource",
  "What the resource holds, so that the model knows what it brings.",
  "Title of the prompt",
  "What the prompt asks the model, so that users know when to pick it.",
  "Title of the page",
  "What the page shows, next to the result of which tool.",
  "What the widget shows, next to the result of which tool."
)

param_description <- function(
  block,
  fun,
  param
) {
  for (tag in roxygen2::block_get_tags(
    block,
    "param"
  )) {
    if (param %in% strsplit(tag$val$name, ",", fixed = TRUE)[[1]]) {
      return(
        trimws(
          sub(
            "^\\S+\\s+",
            "",
            tag$raw
          )
        )
      )
    }
  }
  stop(
    "`",
    fun,
    "`: parameter `",
    param,
    "` has no `@param`",
    if (
      roxygen2::block_has_tags(
        block,
        "inheritParams"
      )
    ) {
      ": `@inheritParams` does not give one to the model, write it in the block"
    },
    "."
  )
}

missing_defaults <- function(
  params
) {
  vapply(
    params,
    identical,
    logical(1),
    quote(
      expr =
    )
  )
}

check_returns <- function(
  returns,
  fun,
  kinds = c(
    "text",
    "table",
    "image",
    "json",
    "content"
  )
) {
  if (
    !isTRUE(
      returns %in% kinds
    )
  ) {
    stop(
      "`",
      fun,
      "` needs `@mcpReturns` ",
      paste(
        utils::head(
          kinds,
          -1
        ),
        collapse = ", "
      ),
      " or ",
      utils::tail(
        kinds,
        1
      ),
      "."
    )
  }
}

completions <- function(
  block,
  fun,
  names
) {
  complete <- list()
  for (tag in roxygen2::block_get_tags(
    block,
    "mcpComplete"
  )) {
    if (length(tag$val) != 2) {
      stop(
        "`",
        fun,
        "` needs `@mcpComplete <argument> <function>`."
      )
    }
    if (!tag$val[[1]] %in% names) {
      stop(
        "`",
        fun,
        "`: `@mcpComplete ",
        tag$val[[1]],
        "` names no argument."
      )
    }
    if (!is.null(complete[[tag$val[[1]]]])) {
      stop(
        "`",
        fun,
        "`: `@mcpComplete ",
        tag$val[[1]],
        "` is given twice."
      )
    }
    check_function(
      block,
      fun,
      "mcpComplete",
      tag$val[[2]]
    )
    complete[[tag$val[[1]]]] <- tag$val[[2]]
  }
  if (length(complete) > 0) {
    complete
  }
}

check_function <- function(
  block,
  fun,
  tag,
  name
) {
  if (
    !exists(
      name,
      envir = environment(
        block$object$value
      ),
      mode = "function"
    )
  ) {
    stop(
      "`",
      fun,
      "`: `@",
      tag,
      "` names `",
      name,
      "`, which is not a function of the package."
    )
  }
}

default_value <- function(
  default
) {
  if (
    is.call(default) &&
      length(default) == 2 &&
      identical(default[[1]], as.name("-")) &&
      is.numeric(default[[2]])
  ) {
    return(
      -default[[2]]
    )
  }
  default
}
