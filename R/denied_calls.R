denied_functions <- c(
  "eval",
  "evalq",
  "eval.parent",
  "parse",
  "str2lang",
  "str2expression",
  "source",
  "sys.source",
  "system",
  "system2",
  "shell",
  "shell.exec"
)

denied_calls <- function(
  fun
) {
  intersect(
    called_functions(
      body(
        fun
      )
    ),
    denied_functions
  )
}

called_functions <- function(
  expr
) {
  if (!is.call(expr) || identical(expr[[1]], as.name("quote"))) {
    return(
      character()
    )
  }
  c(
    function_name(
      expr[[1]]
    ),
    unlist(
      lapply(
        as.list(
          expr
        ),
        called_functions
      )
    )
  )
}

function_name <- function(
  fn
) {
  if (
    is.call(
      fn
    ) &&
      is.symbol(
        fn[[1]]
      ) &&
      as.character(
        fn[[1]]
      ) %in%
        c(
          "::",
          ":::"
        )
  ) {
    fn <- fn[[3]]
  }
  if (
    is.symbol(
      fn
    ) ||
      is_string(
        fn
      )
  ) {
    as.character(
      fn
    )
  }
}
