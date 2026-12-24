test_that("a tagged function becomes a tool named after it", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    )$tools,
    list(
      summarise_runs = list(
        fun = "summarise_runs",
        tool = list(
          name = "summarise_runs",
          title = "Summarise runs",
          description = "Number of runs per year.",
          inputSchema = list(
            type = "object",
            additionalProperties = FALSE
          )
        ),
        returns = "text"
      )
    )
  )
})

test_that("@mcpTool can rename the tool", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool run_summary
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    )$tools$run_summary,
    list(
      fun = "summarise_runs",
      tool = list(
        name = "run_summary",
        title = "Summarise runs",
        description = "Number of runs per year.",
        inputSchema = list(
          type = "object",
          additionalProperties = FALSE
        )
      ),
      returns = "text"
    )
  )
})

test_that("an invalid tool name is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool run/summary
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    ),
    "run/summary"
  )
})

test_that("a function without @mcpTool is not a tool", {
  expect_named(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function() NULL

      #' Helper
      helper <- function() NULL
      "
    )$tools,
    "summarise_runs"
  )
})

test_that("the roclet stops on a known tag it cannot read, on a single tag given twice, and on a tag of another kind", {
  roclet_error <- function(tags, kind = "@mcpTool\n#' @mcpReturns text") {
    tryCatch(
      suppressWarnings(
        roxygen2::roc_proc_text(
          registry_roclet(),
          paste0(
            "#' Summarise runs\n#'\n#' Number of runs per year.\n#' ",
            kind,
            "\n",
            paste0(
              "#' ",
              tags,
              "\n",
              collapse = ""
            ),
            "summarise_runs <- function() NULL\n"
          )
        )
      ),
      error = conditionMessage
    )
  }

  expect_identical(
    c(
      roclet_error(
        "@mcpTask"
      ),
      roclet_error(
        "@mcpReadOnly yes"
      ),
      roclet_error(
        "@mcpReturns json"
      ),
      roclet_error(
        "@mcpCsp connect https://api.example.com"
      ),
      roclet_error(
        "@mcpType year type_integer()",
        "@mcpPrompt"
      )
    ),
    c(
      "`summarise_runs`: `@mcpTask` cannot be read: see the warning of roxygen2 above.",
      "`summarise_runs`: `@mcpReadOnly` cannot be read: see the warning of roxygen2 above.",
      "`summarise_runs`: `@mcpReturns` is given twice.",
      "`summarise_runs`: `@mcpCsp` does not apply to a tool.",
      "`summarise_runs`: `@mcpType` does not apply to a prompt."
    )
  )
})

test_that("a tool or a prompt cannot take a parameter named ..., .required or .description", {
  entry <- function(kind, signature) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Summarise runs
        #'
        #' Number of runs per year.
        #' ",
        kind,
        "
        summarise_runs <- function(",
        signature,
        ") NULL
        "
      )
    )
  }

  expect_error(
    entry(
      "@mcpTool\n#' @mcpReturns text",
      "..."
    ),
    "`summarise_runs`: a tool cannot take a parameter named `...`.",
    fixed = TRUE
  )
  expect_error(
    entry(
      "@mcpPrompt",
      "..."
    ),
    "`summarise_runs`: a prompt cannot take a parameter named `...`.",
    fixed = TRUE
  )
  expect_error(
    entry(
      "@mcpTool\n#' @mcpReturns text",
      ".required"
    ),
    "`summarise_runs`: a tool cannot take a parameter named `.required`.",
    fixed = TRUE
  )
})

test_that("@param x,y describes both parameters, and @inheritParams gives a tool no @param", {
  tool <- function(tags) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Summarise runs
        #'
        #' Number of runs between two years.
        ",
        paste0(
          "#' ",
          tags,
          "\n",
          collapse = ""
        ),
        "#' @mcpTool
        #' @mcpType from type_integer()
        #' @mcpType to type_integer()
        #' @mcpReturns text
        summarise_runs <- function(from, to) NULL
        "
      )
    )$tools$summarise_runs
  }

  expect_identical(
    vapply(
      tool(
        "@param from,to A year."
      )$tool$inputSchema$properties,
      `[[`,
      "",
      "description"
    ),
    c(
      from = "A year.",
      to = "A year."
    )
  )
  expect_error(
    tool(
      "@inheritParams base::seq"
    ),
    "`summarise_runs`: parameter `from` has no `@param`: `@inheritParams` does not give one to the model, write it in the block.",
    fixed = TRUE
  )
})

test_that("one block that is both a tool and a prompt is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Reviews one run.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpPrompt
      review_run <- function() NULL
      "
    ),
    "Two functions are named `review_run`: a tool, a resource and a prompt each need their own function.",
    fixed = TRUE
  )
})

test_that("a tool and a resource of two functions with the same name are an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpTool
      #' @mcpReturns text
      surfaces <- function() NULL

      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      surfaces <- function() NULL
      "
    ),
    "Two functions are named `surfaces`: a tool, a resource and a prompt each need their own function.",
    fixed = TRUE
  )
})

test_that("two tools with the same name are an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool summary
      #' @mcpReturns text
      summarise_runs <- function() NULL

      #' Summarise races
      #'
      #' Number of races per year.
      #' @mcpTool summary
      #' @mcpReturns text
      summarise_races <- function() NULL
      "
    ),
    "Two tools are named `summary`."
  )
})

test_that("the title and description keep their markdown", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise `runs`
      #'
      #' Number of `runs` per year.
      #' @mcpTool
      #' @mcpReturns text
      #' @md
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool[
      c(
        "title",
        "description"
      )
    ],
    list(
      title = "Summarise `runs`",
      description = "Number of `runs` per year."
    )
  )
})

test_that("a tool without description is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` has no description"
  )
})

test_that("@mcpReturns sets what the tool returns", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns table
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$returns,
    "table"
  )
})

test_that("a tool without @mcpReturns is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` needs `@mcpReturns` text, table, image, json or content."
  )
})

test_that("an unknown return kind is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns csv
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` needs `@mcpReturns` text, table, image, json or content."
  )
})

write_registry <- function(
  registry
) {
  path <- tempfile()
  dir.create(
    file.path(
      path,
      "R"
    ),
    recursive = TRUE
  )
  roxygen2::roclet_output(
    registry_roclet(),
    list(
      tools = registry,
      resources = list(),
      prompts = list()
    ),
    base_path = path
  )
  file.path(
    path,
    "R",
    "mordew_registry.R"
  )
}

test_that("the registry is written one element per line", {
  expect_equal(
    readLines(
      write_registry(
        list(
          summarise_runs = list(
            fun = "summarise_runs",
            returns = "text"
          )
        )
      )
    ),
    c(
      "# Generated by mordew: do not edit by hand.",
      "",
      "mordew_registry <- list(",
      "  summarise_runs = list(",
      "    fun = \"summarise_runs\",",
      "    returns = \"text\"",
      "  )",
      ")",
      "",
      "mordew_resources <- list()",
      "",
      "mordew_prompts <- list()"
    )
  )
})

test_that("the written registry sources back to the same list", {
  registry <- list(
    summarise_runs = list(
      fun = "summarise_runs",
      tool = list(
        name = "summarise_runs",
        title = "Summarise `runs`",
        description = "Number of \"runs\".\nPer year."
      ),
      returns = "text"
    )
  )
  env <- new.env()
  sys.source(
    write_registry(
      registry
    ),
    envir = env
  )
  expect_equal(
    env$mordew_registry,
    registry
  )
})

test_that("a tool name that is not an R name is backquoted", {
  expect_contains(
    readLines(
      write_registry(
        list(
          `run-summary` = list(
            fun = "summarise_runs"
          )
        )
      )
    ),
    "  `run-summary` = list("
  )
})

test_that("a package without tools gets an empty registry", {
  expect_contains(
    readLines(
      write_registry(
        list()
      )
    ),
    "mordew_registry <- list()"
  )
})

test_that("annotation tags declare the safe side", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpClosedWorld
      #' @mcpReadOnly
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool$annotations,
    list(
      readOnlyHint = TRUE,
      openWorldHint = FALSE
    )
  )
})

test_that("redundant annotation tags next to @mcpReadOnly are accepted", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpReadOnly
      #' @mcpNonDestructive
      #' @mcpIdempotent
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool$annotations,
    list(
      readOnlyHint = TRUE,
      destructiveHint = FALSE,
      idempotentHint = TRUE
    )
  )
})

test_that("a tool without annotation tags sends no annotations", {
  expect_false(
    "annotations" %in%
      names(
        roxygen2::roc_proc_text(
          registry_roclet(),
          "
          #' Summarise runs
          #'
          #' Number of runs per year.
          #' @mcpTool
          #' @mcpReturns text
          summarise_runs <- function() NULL
          "
        )$tools$summarise_runs$tool
      )
  )
})

test_that("@mcpLimit rows caps the rows of a table tool", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns table
      #' @mcpLimit rows 500
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$limit,
    list(
      rows = 500L
    )
  )
})

test_that("@mcpLimit rows caps the rows of a table resource", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Runs
      #'
      #' Every run.
      #' @mcpResource runlog://runs
      #' @mcpReturns table
      #' @mcpLimit rows 60
      runs <- function() NULL
      "
    )$resources[["runlog://runs"]]$limit,
    list(
      rows = 60L
    )
  )
})

test_that("a tool without @mcpLimit has no limit", {
  expect_false(
    "limit" %in%
      names(
        roxygen2::roc_proc_text(
          registry_roclet(),
          "
          #' Summarise runs
          #'
          #' Number of runs per year.
          #' @mcpTool
          #' @mcpReturns table
          summarise_runs <- function() NULL
          "
        )$tools$summarise_runs
      )
  )
})

test_that("a limit other than rows is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns table
      #' @mcpLimit seconds 10
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` needs `@mcpLimit rows <n>`, with n a positive integer."
  )
})

test_that("a row limit that is not a positive integer is an error", {
  for (n in c("0", "many", "99999999999")) {
    expect_error(
      roxygen2::roc_proc_text(
        registry_roclet(),
        paste0(
          "
          #' Summarise runs
          #'
          #' Number of runs per year.
          #' @mcpTool
          #' @mcpReturns table
          #' @mcpLimit rows ",
          n,
          "
          summarise_runs <- function() NULL
          "
        )
      ),
      "`summarise_runs` needs `@mcpLimit rows <n>`, with n a positive integer up to 2147483647.",
      fixed = TRUE
    )
  }
})

test_that("a row limit on a tool that does not return a table is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpLimit rows 500
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` returns text: `@mcpLimit rows` needs `@mcpReturns table`."
  )
})

test_that("@mcpType and @param build the inputSchema", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param surface Running surface.
      #' @param year Four-digit `year`.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType year type_integer(min = 2015)
      #' @mcpType surface type_enum(c(\"road\", \"trail\"))
      #' @md
      summarise_runs <- function(surface, year) NULL
      "
    )$tools$summarise_runs$tool$inputSchema,
    list(
      type = "object",
      properties = list(
        surface = list(
          type = "string",
          enum = list(
            "road",
            "trail"
          ),
          description = "Running surface."
        ),
        year = list(
          type = "integer",
          minimum = 2015,
          description = "Four-digit `year`."
        )
      ),
      required = list(
        "surface",
        "year"
      ),
      additionalProperties = FALSE
    )
  )
})

test_that("an @mcpType expression that is not a type is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Four-digit year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType year integer
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: `@mcpType year` is not a mordew type."
  )
})

test_that("a typed parameter without @param is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType year type_integer()
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: parameter `year` has no `@param`."
  )
})

test_that("unnamed lists are written back as unnamed lists", {
  registry <- list(
    summarise_runs = list(
      required = list(
        "surface",
        "year"
      )
    )
  )
  env <- new.env()
  sys.source(
    write_registry(
      registry
    ),
    envir = env
  )
  expect_equal(
    env$mordew_registry,
    registry
  )
})

test_that("a parameter without @mcpType is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Four-digit year.
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: parameter `year` has no `@mcpType`."
  )
})

test_that("an @mcpType naming no parameter is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Four-digit year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType yaer type_integer()
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: `@mcpType yaer` names no parameter."
  )
})

test_that("two @mcpType for the same parameter are an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Year.
      #' @mcpTool
      #' @mcpType year type_integer()
      #' @mcpType year type_string()
      #' @mcpReturns text
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: parameter `year` has two `@mcpType`."
  )
})

test_that("a default value that its type refuses is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Year.
      #' @mcpTool
      #' @mcpType year type_integer(required = FALSE)
      #' @mcpReturns text
      summarise_runs <- function(year = 'all') NULL
      "
    ),
    "`summarise_runs`: the default of `year` does not fit its `@mcpType`: it must be of type integer."
  )
})

test_that("a negative default is checked against its type, and offered in the form of @mcpElicit", {
  tool <- function(type) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Shift a run
        #'
        #' Moves a run by some days.
        #' @param days Days to move the run by.
        #' @mcpTool
        #' @mcpType days ",
        type,
        "
        #' @mcpConfirm Move the run?
        #' @mcpElicit days
        #' @mcpReturns text
        shift_run <- function(days = -5L) NULL
        "
      )
    )$tools$shift_run
  }

  expect_error(
    tool(
      "type_integer(min = 1, required = FALSE)"
    ),
    "`shift_run`: the default of `days` does not fit its `@mcpType`: it must be at least 1.",
    fixed = TRUE
  )
  expect_identical(
    tool(
      "type_integer(required = FALSE)"
    )$elicit$requestedSchema$properties$days$default,
    -5L
  )
})

test_that("a resource whose URI is not one is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource not a uri
      surfaces <- function() NULL
      "
    ),
    "`surfaces`: `not a uri` is not a URI: it needs a scheme, as in `runlog://surfaces`."
  )
})

test_that("required = FALSE without a default value is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Four-digit year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType year type_integer(required = FALSE)
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: parameter `year` needs `required = FALSE` if and only if it has a default value."
  )
})

test_that("a default value without required = FALSE is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param year Four-digit year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType year type_integer()
      summarise_runs <- function(year = 2024) NULL
      "
    ),
    "`summarise_runs`: parameter `year` needs `required = FALSE` if and only if it has a default value."
  )
})

test_that("a parameter with a default value and required = FALSE is optional", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #' @param surface Running surface.
      #' @param year Four-digit year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpType surface type_string()
      #' @mcpType year type_integer(required = FALSE)
      summarise_runs <- function(surface, year = 2024) NULL
      "
    )$tools$summarise_runs$tool$inputSchema$required,
    list(
      "surface"
    )
  )
})

test_that("a parameter description stops at its text", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Summarise runs
      #'
      #' Number of runs per year.
      #'
      #' @param year Four-digit year.
      #'
      #' @mcpTool
      #' @mcpType year type_integer()
      #' @mcpReturns text
      summarise_runs <- function(year) NULL
      "
    )$tools$summarise_runs$tool$inputSchema$properties$year$description,
    "Four-digit year."
  )
})

test_that("a tool without title is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' @description Number of runs per year.
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` has no title"
  )
})

test_that("a tool tag on an object that is not a function is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Runs
      #'
      #' Number of runs.
      #' @mcpTool
      #' @mcpReturns text
      runs <- 12
      "
    ),
    "`runs` is not a function"
  )
})

test_that("the registry is written in ASCII and sources back to the same strings", {
  registry <- list(
    summarise_runs = list(
      description = "Répète le texte \U0001f3c3."
    )
  )
  file <- write_registry(
    registry
  )
  env <- new.env()
  sys.source(
    file,
    envir = env
  )

  expect_true(
    all(
      utf8ToInt(
        paste(
          readLines(
            file,
            encoding = "UTF-8"
          ),
          collapse = ""
        )
      ) <
        128
    )
  )
  expect_identical(
    env$mordew_registry,
    registry
  )
})

test_that("the registry writes the names that are not ASCII as keys that parse", {
  registry <- list(
    runs_of = list(
      properties = list(
        "année" = list(
          type = "integer"
        )
      )
    ),
    "runlog://café/x" = list(
      fun = "café"
    )
  )
  file <- write_registry(
    registry
  )
  env <- new.env()
  sys.source(
    file,
    envir = env
  )

  expect_identical(
    env$mordew_registry,
    registry
  )
})

test_that("a function tagged @mcpResource becomes a resource keyed by its URI", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      surfaces <- function() NULL
      "
    )$resources,
    list(
      "runlog://surfaces" = list(
        fun = "surfaces",
        resource = list(
          uri = "runlog://surfaces",
          name = "surfaces",
          title = "Surfaces",
          description = "The surfaces a run can be on.",
          mimeType = "text/plain"
        ),
        returns = "text"
      )
    )
  )
})

test_that("a URI template becomes a resource template keyed by it", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Runs of a year
      #'
      #' The runs of one year.
      #' @mcpResource runlog://runs/{year}
      runs <- function(year) NULL
      "
    )$resources,
    list(
      "runlog://runs/{year}" = list(
        fun = "runs",
        resource = list(
          uriTemplate = "runlog://runs/{year}",
          name = "runs",
          title = "Runs of a year",
          description = "The runs of one year.",
          mimeType = "text/plain"
        ),
        returns = "text"
      )
    )
  )
})

test_that("the arguments of a resource must be the variables of its URI", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Runs of a year
      #'
      #' The runs of one year.
      #' @mcpResource runlog://runs/{year}
      runs <- function() NULL
      "
    ),
    "The arguments of `runs` must be the variables of `runlog://runs/{year}`.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      surfaces <- function(type) NULL
      "
    ),
    "The arguments of `surfaces` must be the variables of `runlog://surfaces`.",
    fixed = TRUE
  )
})

test_that("a URI template variable other than {name} is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Runs of a year
      #'
      #' The runs of one year.
      #' @mcpResource runlog://runs{?year}
      runs <- function(year) NULL
      "
    ),
    "`runlog://runs{?year}`: `{?year}` is not supported, only `{name}` variables are.",
    fixed = TRUE
  )
})

test_that("@mcpReturns sets what a resource returns and its MIME type", {
  resource_kind <- function(
    returns
  ) {
    entry <- roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Surfaces
        #'
        #' The surfaces a run can be on.
        #' @mcpResource runlog://surfaces
        #' @mcpReturns ",
        returns,
        "
        surfaces <- function() NULL
        "
      )
    )$resources[["runlog://surfaces"]]
    c(
      entry$returns,
      entry$resource$mimeType
    )
  }

  expect_identical(
    resource_kind(
      "text"
    ),
    c(
      "text",
      "text/plain"
    )
  )
  expect_identical(
    resource_kind(
      "table"
    ),
    c(
      "table",
      "text/markdown"
    )
  )
  expect_identical(
    resource_kind(
      "json"
    ),
    c(
      "json",
      "application/json"
    )
  )
  expect_identical(
    resource_kind(
      "image"
    ),
    c(
      "image",
      "image/png"
    )
  )
})

test_that("an unknown return kind of a resource is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      #' @mcpReturns csv
      surfaces <- function() NULL
      "
    ),
    "`surfaces` needs `@mcpReturns` text, table, image, json or html."
  )
})

test_that("a ui:// resource that returns html is the page of an MCP App", {
  expect_identical(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource ui://runlog/year-chart
      #' @mcpReturns html
      year_chart <- function() NULL
      "
    )$resources[["ui://runlog/year-chart"]]$resource$mimeType,
    "text/html;profile=mcp-app"
  )
})

test_that("@mcpApp links a tool to the page of its MCP App", {
  expect_identical(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource ui://runlog/year-chart
      #' @mcpReturns html
      year_chart <- function() NULL

      #' Year summary
      #'
      #' Returns the totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpApp ui://runlog/year-chart
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool[["_meta"]],
    list(
      ui = list(
        resourceUri = "ui://runlog/year-chart"
      )
    )
  )
})

test_that("@mcpApp takes the ui:// URI of a page of the package", {
  app_tool <- function(
    uri
  ) {
    paste0(
      "
      #' Year summary
      #'
      #' Returns the totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpApp ",
      uri,
      "
      summarise_runs <- function() NULL
      "
    )
  }

  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      app_tool(
        "runlog://year-chart"
      )
    ),
    "`summarise_runs`: `@mcpApp` takes the `ui://` URI of a page.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      app_tool(
        "ui://runlog/year-chart"
      )
    ),
    "`summarise_runs`: the page `ui://runlog/year-chart` of `@mcpApp` is not a resource of the server.",
    fixed = TRUE
  )
})

test_that("@mcpVisibility says who may call a tool: the model, the page of an MCP App, or both", {
  visibility <- function(
    words
  ) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Year totals
        #'
        #' Returns the totals of one year, for the page.
        #' @mcpTool
        #' @mcpReturns text
        #' @mcpVisibility ",
        words,
        "
        year_totals <- function() NULL
        "
      )
    )$tools$year_totals$tool[["_meta"]]
  }

  expect_identical(
    visibility(
      "app"
    ),
    list(
      ui = list(
        visibility = list(
          "app"
        )
      )
    )
  )
  expect_identical(
    visibility(
      "model app"
    ),
    list(
      ui = list(
        visibility = list(
          "model",
          "app"
        )
      )
    )
  )
  expect_identical(
    visibility(
      "app app"
    ),
    list(
      ui = list(
        visibility = list(
          "app"
        )
      )
    )
  )
  expect_error(
    visibility(
      "user"
    ),
    "`year_totals`: `@mcpVisibility` takes `model`, `app` or both.",
    fixed = TRUE
  )
})

test_that("the tags of a page fill its _meta.ui: domains, permissions, domain and border", {
  expect_identical(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource ui://runlog/year-chart
      #' @mcpReturns html
      #' @mcpCsp connect https://api.runlog.example
      #' @mcpCsp resource https://cdn.jsdelivr.net https://fonts.example
      #' @mcpCsp frame https://maps.example
      #' @mcpCsp baseUri https://runlog.example
      #' @mcpPermission clipboardWrite geolocation
      #' @mcpDomain runlog.example
      #' @mcpBorder false
      year_chart <- function() NULL
      "
    )$resources[["ui://runlog/year-chart"]]$resource[["_meta"]],
    list(
      ui = list(
        csp = list(
          connectDomains = list(
            "https://api.runlog.example"
          ),
          resourceDomains = list(
            "https://cdn.jsdelivr.net",
            "https://fonts.example"
          ),
          frameDomains = list(
            "https://maps.example"
          ),
          baseUriDomains = list(
            "https://runlog.example"
          )
        ),
        permissions = list(
          clipboardWrite = empty_object(),
          geolocation = empty_object()
        ),
        domain = "runlog.example",
        prefersBorder = FALSE
      )
    )
  )
})

test_that("the tags of a page are checked, and only for a page", {
  page <- function(
    tag,
    uri = "ui://runlog/year-chart",
    returns = "html"
  ) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Year chart
        #'
        #' A chart of the totals of a year.
        #' @mcpResource ",
        uri,
        "
        #' @mcpReturns ",
        returns,
        "
        #' ",
        tag,
        "
        year_chart <- function() NULL
        "
      )
    )
  }

  expect_error(
    page(
      "@mcpCsp script https://cdn.jsdelivr.net"
    ),
    "`year_chart`: `@mcpCsp` takes connect, resource, frame or baseUri, then one domain or more.",
    fixed = TRUE
  )
  expect_error(
    page(
      "@mcpCsp connect"
    ),
    "`year_chart`: `@mcpCsp` takes connect, resource, frame or baseUri, then one domain or more.",
    fixed = TRUE
  )
  for (domain in c(
    "*",
    "https://cdn.jsdelivr.net;script-src",
    "cdn.jsdelivr.net"
  )) {
    expect_error(
      page(
        paste(
          "@mcpCsp resource",
          domain
        )
      ),
      paste0(
        "`year_chart`: `@mcpCsp` takes origins, such as `https://cdn.example.com`, not `",
        domain,
        "`."
      ),
      fixed = TRUE
    )
  }
  expect_no_error(
    page(
      "@mcpCsp connect https://*.runlog.example wss://live.runlog.example:8443"
    )
  )
  expect_error(
    page(
      "@mcpPermission camera usb"
    ),
    "`year_chart`: `@mcpPermission` takes camera, microphone, geolocation or clipboardWrite.",
    fixed = TRUE
  )
  expect_error(
    page(
      "@mcpBorder no"
    ),
    "`year_chart`: `@mcpBorder` takes true or false.",
    fixed = TRUE
  )
  expect_error(
    page(
      "@mcpDomain runlog.example",
      "runlog://year-chart",
      "text"
    ),
    "`year_chart`: `@mcpCsp`, `@mcpPermission`, `@mcpDomain` and `@mcpBorder` are for the page of an MCP App, with a `ui://` URI.",
    fixed = TRUE
  )
})

test_that("@mcpWidget names the function that draws the result of a tool for its page", {
  widget_tool <- function(
    app
  ) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Year chart
        #'
        #' A chart of the totals of a year.
        #' @mcpResource ui://runlog/widget
        #' @mcpReturns html
        widget_page <- function() NULL

        plot_totals <- function(value) NULL

        #' Year summary
        #'
        #' Returns the totals of one year.
        #' @mcpTool
        #' @mcpReturns table
        #' @mcpWidget plot_totals",
        app,
        "
        summarise_runs <- function() NULL
        "
      )
    )
  }

  expect_identical(
    widget_tool(
      "\n#' @mcpApp ui://runlog/widget"
    )$tools$summarise_runs$widget,
    "plot_totals"
  )
  expect_error(
    widget_tool(
      ""
    ),
    "`summarise_runs`: `@mcpWidget` needs `@mcpApp`, the page that shows the widget.",
    fixed = TRUE
  )
})

test_that("a ui:// URI and @mcpReturns html go together", {
  page_error <- "`year_chart`: a `ui://` URI and `@mcpReturns html` go together, for the page of an MCP App."
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource ui://runlog/year-chart
      year_chart <- function() NULL
      "
    ),
    page_error,
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource runlog://year-chart
      #' @mcpReturns html
      year_chart <- function() NULL
      "
    ),
    page_error,
    fixed = TRUE
  )
})

test_that("a resource without title is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' @description The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      surfaces <- function() NULL
      "
    ),
    "`surfaces` has no title"
  )
})

test_that("a resource without description is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #' @mcpResource runlog://surfaces
      surfaces <- function() NULL
      "
    ),
    "`surfaces` has no description: clients use it to tell the model what the resource holds."
  )
})

test_that("a resource tag on an object that is not a function is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      surfaces <- 'road, trail, track'
      "
    ),
    "`surfaces` is not a function: only a function can be a resource."
  )
})

test_that("two resources with the same URI are an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      surfaces <- function() NULL

      #' Terrains
      #'
      #' The terrains a run can be on.
      #' @mcpResource runlog://surfaces
      terrains <- function() NULL
      "
    ),
    "Two resources have the URI `runlog://surfaces`."
  )
})

test_that("a function tagged @mcpPrompt becomes a prompt named after it", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @param run_id ID of the run.
      #' @param tone Tone of the review.
      #' @mcpPrompt
      review_run <- function(run_id, tone = 'kind') NULL
      "
    )$prompts,
    list(
      review_run = list(
        fun = "review_run",
        prompt = list(
          name = "review_run",
          title = "Review a run",
          description = "Asks for a review of one run.",
          arguments = list(
            list(
              name = "run_id",
              description = "ID of the run.",
              required = TRUE
            ),
            list(
              name = "tone",
              description = "Tone of the review.",
              required = FALSE
            )
          )
        )
      )
    )
  )
})

test_that("a prompt argument without @param is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @mcpPrompt
      review_run <- function(run_id) NULL
      "
    ),
    "`review_run`: parameter `run_id` has no `@param`."
  )
})

test_that("a prompt without description is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #' @mcpPrompt
      review_run <- function() NULL
      "
    ),
    "`review_run` has no description: clients show it to users to pick the prompt."
  )
})

test_that("a prompt tag on an object that is not a function is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @mcpPrompt
      review_run <- 'Review the run.'
      "
    ),
    "`review_run` is not a function: only a function can be a prompt."
  )
})

test_that("two prompts with the same name are an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @mcpPrompt
      review_run <- function() NULL

      #' Review a run again
      #'
      #' Asks for a second review of one run.
      #' @mcpPrompt
      review_run <- function() NULL
      "
    ),
    "Two prompts are named `review_run`."
  )
})

test_that("the written registry sources back the prompts", {
  prompts <- list(
    review_run = list(
      fun = "review_run",
      prompt = list(
        name = "review_run",
        arguments = list()
      )
    )
  )
  path <- tempfile()
  dir.create(
    file.path(
      path,
      "R"
    ),
    recursive = TRUE
  )
  roxygen2::roclet_output(
    registry_roclet(),
    list(
      tools = list(),
      resources = list(),
      prompts = prompts
    ),
    base_path = path
  )
  env <- new.env()
  sys.source(
    file.path(
      path,
      "R",
      "mordew_registry.R"
    ),
    envir = env
  )

  expect_equal(
    env$mordew_prompts,
    prompts
  )
})

test_that("@mcpComplete links an argument of a prompt to its completion function", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      complete_run_ids <- function(value, context) NULL

      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @param run_id ID of the run.
      #' @mcpPrompt
      #' @mcpComplete run_id complete_run_ids
      review_run <- function(run_id) NULL
      "
    )$prompts$review_run$complete,
    list(
      run_id = "complete_run_ids"
    )
  )
})

test_that("@mcpComplete links a variable of a resource template to its completion function", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      complete_years <- function(value, context) NULL

      #' Runs of a year
      #'
      #' The runs of one year.
      #' @mcpResource runlog://runs/{year}
      #' @mcpComplete year complete_years
      runs <- function(year) NULL
      "
    )$resources[["runlog://runs/{year}"]]$complete,
    list(
      year = "complete_years"
    )
  )
})

test_that("@mcpComplete and @mcpWidget need a function of the package, and one @mcpComplete per argument", {
  prompt <- function(tags) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        complete_run_ids <- function(value, context) NULL

        #' Review a run
        #'
        #' Asks for a review of one run.
        #' @param run_id ID of the run.
        #' @mcpPrompt
        ",
        paste0(
          "#' ",
          tags,
          "\n",
          collapse = ""
        ),
        "review_run <- function(run_id) NULL
        "
      )
    )
  }

  expect_error(
    prompt(
      "@mcpComplete run_id nofn"
    ),
    "`review_run`: `@mcpComplete` names `nofn`, which is not a function of the package.",
    fixed = TRUE
  )
  expect_error(
    prompt(
      c(
        "@mcpComplete run_id complete_run_ids",
        "@mcpComplete run_id complete_run_ids"
      )
    ),
    "`review_run`: `@mcpComplete run_id` is given twice.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource ui://runlog/widget
      #' @mcpReturns html
      widget_page <- function() NULL

      #' Year summary
      #'
      #' Returns the totals of one year.
      #' @mcpTool
      #' @mcpReturns table
      #' @mcpWidget no_such_fn
      #' @mcpApp ui://runlog/widget
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs`: `@mcpWidget` names `no_such_fn`, which is not a function of the package.",
    fixed = TRUE
  )
})

test_that("an @mcpComplete naming no argument is an error", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @param run_id ID of the run.
      #' @mcpPrompt
      #' @mcpComplete distance complete_distances
      review_run <- function(run_id) NULL
      "
    ),
    "`review_run`: `@mcpComplete distance` names no argument."
  )
})

test_that("@mcpComplete needs an argument and a function", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Review a run
      #'
      #' Asks for a review of one run.
      #' @param run_id ID of the run.
      #' @mcpPrompt
      #' @mcpComplete run_id
      review_run <- function(run_id) NULL
      "
    ),
    "`review_run` needs `@mcpComplete <argument> <function>`."
  )
})

test_that("@mcpOutput sets the output schema of a tool", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns json
      #' @mcpOutput type_object(runs = type_integer(), distance = type_number())
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool$outputSchema,
    type_object(
      runs = type_integer(),
      distance = type_number()
    )$schema
  )
})

test_that("an @mcpOutput that is not an object type is an error", {
  output_error <- function(
    output
  ) {
    expect_error(
      roxygen2::roc_proc_text(
        registry_roclet(),
        paste0(
          "
          #' Year summary
          #'
          #' Totals of one year.
          #' @mcpTool
          #' @mcpReturns json
          #' @mcpOutput ",
          output,
          "
          summarise_runs <- function() NULL
          "
        )
      ),
      "`summarise_runs`: `@mcpOutput` must be a type_object().",
      fixed = TRUE
    )
  }

  output_error(
    "type_string()"
  )
  output_error(
    "42"
  )
})

test_that("@mcpOutput needs @mcpReturns json", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns table
      #' @mcpOutput type_object(runs = type_integer())
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs` has an `@mcpOutput`: it needs `@mcpReturns json`."
  )
})


test_that("@mcpIcon gives a tool its icons", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpIcon https://example.org/run.png mimeType=image/png sizes=48x48,96x96 theme=dark
      #' @mcpIcon data:image/svg+xml;base64,PHN2Zz4= sizes=any
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool$icons,
    list(
      list(
        src = "https://example.org/run.png",
        mimeType = "image/png",
        sizes = list(
          "48x48",
          "96x96"
        ),
        theme = "dark"
      ),
      list(
        src = "data:image/svg+xml;base64,PHN2Zz4=",
        sizes = list(
          "any"
        )
      )
    )
  )
})

test_that("@mcpIcon gives resources and prompts their icons", {
  registry <- roxygen2::roc_proc_text(
    registry_roclet(),
    "
    #' Surfaces
    #'
    #' The surfaces a run can be on.
    #' @mcpResource runlog://surfaces
    #' @mcpIcon https://example.org/surfaces.png
    surfaces <- function() NULL

    #' Review a run
    #'
    #' Asks for a review of one run.
    #' @mcpPrompt
    #' @mcpIcon https://example.org/review.png
    review_run <- function() NULL
    "
  )

  expect_equal(
    list(
      registry$resources[["runlog://surfaces"]]$resource$icons,
      registry$prompts$review_run$prompt$icons
    ),
    list(
      list(
        list(
          src = "https://example.org/surfaces.png"
        )
      ),
      list(
        list(
          src = "https://example.org/review.png"
        )
      )
    )
  )
})

test_that("an @mcpIcon that the specification does not allow is an error", {
  icon_error <- function(
    icon,
    message
  ) {
    expect_error(
      roxygen2::roc_proc_text(
        registry_roclet(),
        paste0(
          "
          #' Year summary
          #'
          #' Totals of one year.
          #' @mcpTool
          #' @mcpReturns text
          #' @mcpIcon ",
          icon,
          "
          summarise_runs <- function() NULL
          "
        )
      ),
      message,
      fixed = TRUE
    )
  }

  icon_error(
    "ftp://example.org/run.png",
    "`summarise_runs`: an icon needs an http, https or data URI, or the path of a file of the package, not `ftp://example.org/run.png`."
  )
  icon_error(
    "https:",
    "`summarise_runs`: an icon needs an http, https or data URI, or the path of a file of the package, not `https:`."
  )
  icon_error(
    "https://example.org/run.png sizes=",
    "`summarise_runs`: icon sizes are WxH or any, not ``."
  )
  icon_error(
    "https://example.org/run.png mimeType=png",
    "`summarise_runs`: an icon MIME type is an image type, such as image/png, not `png`."
  )
  icon_error(
    "data:image/svg+xml;utf8,<svg/> <g/>",
    "`summarise_runs`: `@mcpIcon` takes mimeType=, sizes= and theme=, not `<g/>`: a data URI holds no space, encode it."
  )
  icon_error(
    "https://example.org/run.png color=red",
    "`summarise_runs`: `@mcpIcon` takes mimeType=, sizes= and theme=, not `color=red`."
  )
  icon_error(
    "https://example.org/run.png sizes=48",
    "`summarise_runs`: icon sizes are WxH or any, not `48`."
  )
  icon_error(
    "https://example.org/run.png theme=blue",
    "`summarise_runs`: an icon theme is light or dark, not `blue`."
  )
})

test_that("@mcpIcon takes the path of an image file of the package, and embeds it", {
  dir <- withr::local_tempdir()
  writeLines(
    "<svg xmlns='http://www.w3.org/2000/svg'/>",
    file.path(
      dir,
      "run.svg"
    )
  )
  withr::local_dir(
    dir
  )

  expect_identical(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpIcon run.svg sizes=any
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool$icons,
    list(
      list(
        src = paste0(
          "data:image/svg+xml;base64,",
          file_base64(
            "run.svg"
          )
        ),
        mimeType = "image/svg+xml",
        sizes = list(
          "any"
        )
      )
    )
  )
})

test_that("mcp_server() refuses an empty icon", {
  expect_error(
    mcp_server(
      "runlog",
      "1.0.0",
      "Answers about runs.",
      icons = ""
    ),
    "`runlog`: an icon needs an http, https or data URI, or the path of a file of the package, not ``.",
    fixed = TRUE
  )
})

test_that("the tags of an app refuse what the documentation says they refuse, quoting what was written", {
  page <- function(tag) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Year chart
        #'
        #' A chart of the totals of a year.
        #' @mcpResource ui://runlog/year-chart
        #' @mcpReturns html
        #' ",
        tag,
        "
        year_chart <- function() NULL
        "
      )
    )
  }

  expect_error(
    page(
      "@mcpDomain a.example b.example"
    ),
    "`year_chart`: `@mcpDomain` takes one domain, not `a.example b.example`.",
    fixed = TRUE
  )
  expect_error(
    page(
      "@mcpCsp connect https://api.example.com/v1"
    ),
    "`year_chart`: `@mcpCsp` takes origins, such as `https://cdn.example.com`, not `https://api.example.com/v1`.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      #' @mcpApp ui://runlog/page ui://runlog/page
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs`: `@mcpApp` takes the `ui://` URI of one page, not `ui://runlog/page ui://runlog/page`.",
    fixed = TRUE
  )
})

test_that("@mcpReturns content is a kind of tools only", {
  expect_equal(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns content
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$returns,
    "content"
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' The surfaces a run can be on.
      #' @mcpResource runlog://surfaces
      #' @mcpReturns content
      surfaces <- function() NULL
      "
    ),
    "`surfaces` needs `@mcpReturns` text, table, image, json or html."
  )
})

test_that("@mcpTask lets a tool run as a task", {
  task_tool <- function(
    support
  ) {
    roxygen2::roc_proc_text(
      registry_roclet(),
      paste0(
        "
        #' Year summary
        #'
        #' Totals of one year.
        #' @mcpTool
        #' @mcpReturns text
        #' @mcpTask ",
        support,
        "
        summarise_runs <- function() NULL
        "
      )
    )$tools$summarise_runs$tool$execution
  }

  expect_equal(
    task_tool(
      "optional"
    ),
    list(
      taskSupport = "optional"
    )
  )
  expect_equal(
    task_tool(
      "required"
    ),
    list(
      taskSupport = "required"
    )
  )
  expect_error(
    task_tool(
      "sometimes"
    ),
    "`summarise_runs` needs `@mcpTask optional` or `@mcpTask required`.",
    fixed = TRUE
  )
})

elicit_tool <- function(
  tags,
  signature = "run_id, note = \"\", surface"
) {
  roxygen2::roc_proc_text(
    registry_roclet(),
    paste0(
      "
      #' Note a run
      #'
      #' Adds the note of the user to a run.
      #' @param run_id ID of the run.
      #' @param note Note on the run.
      #' @param surface Surface of the run.
      #' @mcpTool
      #' @mcpType run_id type_integer()
      #' @mcpType note type_string(max_length = 200, required = FALSE)
      #' @mcpType surface type_enum(c(\"road\", \"trail\"), titles = c(\"Road\", \"Trail\"))
      #' @mcpReturns text
      ",
      paste0(
        "#' ",
        tags,
        collapse = "\n"
      ),
      "
      note_run <- function(",
      signature,
      ") NULL
      "
    )
  )$tools$note_run
}

test_that("@mcpElicit keeps a default that JSON cannot write out of the form", {
  entry <- elicit_tool(
    c(
      "@mcpConfirm Add a note to run {run_id}?",
      "@mcpElicit note"
    ),
    "run_id, note = NA_character_, surface"
  )

  expect_identical(
    entry$elicit$requestedSchema$properties$note,
    list(
      type = "string",
      maxLength = 200,
      description = "Note on the run."
    )
  )
})

test_that("@mcpElicit asks the user for a parameter, which the model no longer sees", {
  entry <- elicit_tool(
    c(
      "@mcpConfirm Add a note to run {run_id}?",
      "@mcpElicit note",
      "@mcpElicit surface"
    )
  )

  expect_identical(
    names(
      entry$tool$inputSchema$properties
    ),
    "run_id"
  )
  expect_identical(
    entry$tool$inputSchema$required,
    list(
      "run_id"
    )
  )
  expect_equal(
    entry$elicit,
    list(
      message = "Add a note to run {run_id}?",
      requestedSchema = list(
        type = "object",
        properties = list(
          note = list(
            type = "string",
            maxLength = 200,
            description = "Note on the run.",
            default = ""
          ),
          surface = list(
            type = "string",
            oneOf = list(
              list(
                const = "road",
                title = "Road"
              ),
              list(
                const = "trail",
                title = "Trail"
              )
            ),
            description = "Surface of the run."
          )
        ),
        required = list(
          "surface"
        )
      )
    )
  )
})

test_that("@mcpConfirm alone asks the user to confirm, with an empty form", {
  entry <- elicit_tool(
    "@mcpConfirm Add an empty note to run {run_id}?"
  )

  expect_identical(
    names(
      entry$tool$inputSchema$properties
    ),
    c(
      "run_id",
      "note",
      "surface"
    )
  )
  expect_identical(
    as.character(
      json_line(
        entry$elicit$requestedSchema
      )
    ),
    '{"type":"object","properties":{},"required":[]}'
  )
})

test_that("@mcpConfirm on a tool without parameters asks with an empty form", {
  entry <- roxygen2::roc_proc_text(
    registry_roclet(),
    "
    #' Wipe the log
    #'
    #' Removes every run of the log.
    #' @mcpTool
    #' @mcpConfirm Remove every run?
    #' @mcpReturns text
    wipe_runs <- function() NULL
    "
  )$tools$wipe_runs

  expect_identical(
    as.character(
      json_line(
        entry$elicit$requestedSchema
      )
    ),
    '{"type":"object","properties":{},"required":[]}'
  )
})

test_that("the registry file keeps the properties an object when the user fills every parameter", {
  path <- tempfile()
  dir.create(
    file.path(
      path,
      "R"
    ),
    recursive = TRUE
  )
  roxygen2::roclet_output(
    registry_roclet(),
    list(
      tools = list(
        note_run = elicit_tool(
          c(
            "@mcpConfirm Add a note?",
            "@mcpElicit run_id",
            "@mcpElicit note",
            "@mcpElicit surface"
          )
        )
      ),
      resources = list(),
      prompts = list()
    ),
    base_path = path
  )
  env <- new.env()
  sys.source(
    file.path(
      path,
      "R",
      "mordew_registry.R"
    ),
    envir = env
  )

  expect_identical(
    as.character(
      json_line(
        env$mordew_registry$note_run$tool$inputSchema
      )
    ),
    '{"type":"object","properties":{},"required":[],"additionalProperties":false}'
  )
})

test_that("a tag value given twice is an error", {
  expect_error(
    elicit_tool(
      c(
        "@mcpConfirm Add a note?",
        "@mcpElicit note",
        "@mcpElicit note"
      )
    ),
    "`note_run`: `@mcpElicit note` is given twice.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year chart
      #'
      #' A chart of the totals of a year.
      #' @mcpResource ui://runlog/year-chart
      #' @mcpReturns html
      #' @mcpPermission camera camera
      year_chart <- function() NULL
      "
    ),
    "`year_chart`: `@mcpPermission` names `camera` twice.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Laps of a run
      #'
      #' The laps of one run.
      #' @mcpResource runlog://laps/{id}/{id}
      laps <- function(id) NULL
      "
    ),
    "`runlog://laps/{id}/{id}`: `{id}` comes twice.",
    fixed = TRUE
  )
})

test_that("a tool without @mcpConfirm asks nothing", {
  expect_null(
    elicit_tool(
      character()
    )$elicit
  )
})

test_that("the roclet stops on an elicitation that MCP forms cannot carry", {
  expect_error(
    elicit_tool(
      "@mcpElicit note"
    ),
    "`note_run`: `@mcpElicit` needs `@mcpConfirm` to tell the user why the tool asks.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      c(
        "@mcpConfirm Add a note?",
        "@mcpElicit pace"
      )
    ),
    "`note_run`: `@mcpElicit pace` names no parameter.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      c(
        "@mcpConfirm Add a note?",
        "@mcpElicit laps"
      ),
      "run_id, note = \"\", surface, laps"
    ),
    "`note_run`: parameter `laps` has no `@mcpType`.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      c(
        "@mcpConfirm Add the note {note}?",
        "@mcpElicit note"
      )
    ),
    "`note_run`: `@mcpConfirm` quotes `{note}`, which is not a parameter the model gives.",
    fixed = TRUE
  )
})

test_that("@mcpSample asks the model of the client for a parameter, which the model calling the tool no longer sees", {
  entry <- elicit_tool(
    "@mcpSample note Write a note on run {run_id}."
  )

  expect_identical(
    names(
      entry$tool$inputSchema$properties
    ),
    c(
      "run_id",
      "surface"
    )
  )
  expect_equal(
    entry$elicit,
    list(
      message = "Write a note on run {run_id}.",
      requestedSchema = list(
        type = "object",
        properties = list(
          note = list(
            type = "string",
            maxLength = 200,
            description = "Note on the run."
          )
        ),
        required = list(
          "note"
        )
      ),
      method = "sampling/createMessage"
    )
  )
})

test_that("the roclet stops on a sampling that MCP cannot carry", {
  expect_error(
    elicit_tool(
      "@mcpSample run_id Pick a run."
    ),
    "`note_run`: `@mcpSample run_id` needs a string parameter, which gets the text of the model.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      c(
        "@mcpSample note Write a note.",
        "@mcpConfirm Add a note?"
      )
    ),
    "`note_run`: a tool asks the model with `@mcpSample` or the user with `@mcpConfirm`, not both.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      "@mcpSample note Rewrite {note}."
    ),
    "`note_run`: `@mcpSample` quotes `{note}`, which is not a parameter the model gives.",
    fixed = TRUE
  )
})

test_that("@mcpElicit refuses a type that MCP forms do not take", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Note runs
      #'
      #' Adds notes to runs.
      #' @param runs The runs.
      #' @mcpTool
      #' @mcpType runs type_array(type_integer())
      #' @mcpReturns text
      #' @mcpConfirm Note these runs?
      #' @mcpElicit runs
      note_runs <- function(runs) NULL
      "
    ),
    "`note_runs`: `@mcpElicit runs` needs a string, number, integer, boolean or choices type, the only ones MCP forms take.",
    fixed = TRUE
  )
})

schema_tool <- function(
  tags
) {
  roxygen2::roc_proc_text(
    registry_roclet(),
    paste0(
      "
      #' Find a runner
      #'
      #' Finds a runner by name or phone.
      #' @param name Name of the runner.
      #' @param phone Phone of the runner.
      #' @mcpTool
      #' @mcpType name type_string(required = FALSE)
      #' @mcpType phone type_string(required = FALSE)
      #' @mcpReturns text
      ",
      paste0(
        "#' ",
        tags,
        collapse = "\n"
      ),
      "
      find_runner <- function(name = NULL, phone = NULL) NULL
      "
    )
  )$tools$find_runner
}

test_that("@mcpSchema adds JSON Schema keywords to the root of the input schema", {
  schema <- schema_tool(
    "@mcpSchema list(`$schema` = \"https://json-schema.org/draft/2020-12/schema\", anyOf = list(list(required = list(\"name\")), list(required = list(\"phone\"))))"
  )$tool$inputSchema

  expect_identical(
    names(
      schema
    ),
    c(
      "type",
      "properties",
      "additionalProperties",
      "$schema",
      "anyOf"
    )
  )
  expect_identical(
    schema$anyOf,
    list(
      list(
        required = list(
          "name"
        )
      ),
      list(
        required = list(
          "phone"
        )
      )
    )
  )
})

test_that("@mcpSchema writes a required keyword given as a string as an array", {
  expect_identical(
    schema_tool(
      "@mcpSchema list(anyOf = list(list(required = \"name\")))"
    )$tool$inputSchema$anyOf,
    list(
      list(
        required = list(
          "name"
        )
      )
    )
  )
})

test_that("the registry keeps every digit of a number", {
  registry <- list(
    share_runs = list(
      maximum = 1 / 3,
      minimum = 0.1
    )
  )
  file <- write_registry(
    registry
  )
  env <- new.env()
  sys.source(
    file,
    envir = env
  )

  expect_identical(
    env$mordew_registry,
    registry
  )
  expect_match(
    paste(
      readLines(
        file
      ),
      collapse = "\n"
    ),
    "minimum = 0.1\n",
    fixed = TRUE
  )
})

test_that("an explicit @title loses the spaces around it, and a block without a function says so", {
  expect_identical(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' @title   Year summary  
      #' @description Totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    )$tools$summarise_runs$tool$title,
    "Year summary"
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Totals of one year.
      #' @mcpTool
      #' @mcpReturns text
      NULL
      "
    ),
    "The block at <text>:7 documents no function: only a function can be a tool.",
    fixed = TRUE
  )
})

test_that("@mcpSchema takes named keywords, and leaves the ones of @mcpType alone", {
  expect_error(
    schema_tool(
      "@mcpSchema \"draft\""
    ),
    "`find_runner`: `@mcpSchema` must be a named list of JSON Schema keywords.",
    fixed = TRUE
  )
  expect_error(
    schema_tool(
      "@mcpSchema list(required = list(\"name\"))"
    ),
    "`find_runner`: `@mcpSchema` cannot set type, properties, required or additionalProperties, which the `@mcpType` tags write.",
    fixed = TRUE
  )
})

test_that("@mcpHeader mirrors a parameter into an Mcp-Param header, with x-mcp-header", {
  properties <- elicit_tool(
    c(
      "@mcpHeader surface Surface",
      "@mcpHeader run_id Run-Id"
    )
  )$tool$inputSchema$properties

  expect_identical(
    lapply(
      properties,
      `[[`,
      "x-mcp-header"
    ),
    list(
      run_id = "Run-Id",
      note = NULL,
      surface = "Surface"
    )
  )
})

test_that("the roclet stops on an @mcpHeader the specification forbids", {
  expect_error(
    elicit_tool(
      c(
        "@mcpConfirm Add a note?",
        "@mcpElicit note",
        "@mcpHeader note Note"
      )
    ),
    "`note_run`: `@mcpHeader note` names no parameter the model gives.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      "@mcpHeader note Run Note"
    ),
    "`note_run`: `@mcpHeader note` needs a header name made of letters, digits and !#$%&'*+-.^_`|~.",
    fixed = TRUE
  )
  expect_error(
    elicit_tool(
      c(
        "@mcpHeader note Run",
        "@mcpHeader surface run"
      )
    ),
    "`note_run`: `@mcpHeader` names `run` twice, whatever the case.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Pace
      #'
      #' Gives a pace.
      #' @param pace Pace in minutes per km.
      #' @mcpTool
      #' @mcpType pace type_number()
      #' @mcpHeader pace Pace
      #' @mcpReturns text
      pace <- function(pace) NULL
      "
    ),
    "`pace`: `@mcpHeader pace` needs a string, integer or boolean parameter.",
    fixed = TRUE
  )
})

test_that("@mcpIcon in the documentation of the package gives the server its icons, written only when there are some", {
  package <- file.path(
    withr::local_tempfile(),
    "runlog"
  )
  create_mordew_quietly(
    package
  )
  package_block <- function(tags) {
    withr::with_dir(
      package,
      roxygen2::roc_proc_text(
        registry_roclet(),
        paste0(
          "#' runlog\n#'\n#' Answers about runs.\n",
          paste0(
            "#' ",
            tags,
            "\n",
            collapse = ""
          ),
          "\"_PACKAGE\""
        )
      )
    )
  }
  results <- package_block(
    "@mcpIcon https://runlog.example/icon.png mimeType=image/png"
  )
  written <- function(results) {
    path <- tempfile()
    dir.create(
      file.path(
        path,
        "R"
      ),
      recursive = TRUE
    )
    roxygen2::roclet_output(
      registry_roclet(),
      results,
      base_path = path
    )
    env <- new.env()
    sys.source(
      file.path(
        path,
        "R",
        "mordew_registry.R"
      ),
      envir = env
    )
    env$mordew_icons
  }
  icons <- list(
    list(
      src = "https://runlog.example/icon.png",
      mimeType = "image/png"
    )
  )

  expect_identical(
    results$icons,
    icons
  )
  expect_identical(
    written(
      results
    ),
    icons
  )
  expect_null(
    written(
      package_block(
        character()
      )
    )
  )
})

test_that("an @mcpType expression that fails names its function and its parameter", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Year summary
      #'
      #' Returns the totals of one year.
      #' @param year Year of the runs.
      #' @mcpTool
      #' @mcpType year type_integer(min = 5, max = 1)
      #' @mcpReturns text
      summarise_runs <- function(year) NULL
      "
    ),
    "`summarise_runs`: `@mcpType year`: `min` must not be above `max`.",
    fixed = TRUE
  )
})

test_that("the roclet stops on a title or a description left as the template wrote it", {
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Title of the tool
      #'
      #' Number of runs per year.
      #'
      #' @mcpTool
      #' @mcpReturns text
      summarise_runs <- function() NULL
      "
    ),
    "`summarise_runs`: write its title, which clients show: \"Title of the tool\" is the text of the template.",
    fixed = TRUE
  )
  expect_error(
    roxygen2::roc_proc_text(
      registry_roclet(),
      "
      #' Surfaces
      #'
      #' What the resource holds, so that the model knows what it
      #' brings.
      #'
      #' @mcpResource runlog://surfaces
      surfaces <- function() NULL
      "
    ),
    "`surfaces`: write its description, which clients show: \"What the resource holds, so that the model knows what it brings.\" is the text of the template.",
    fixed = TRUE
  )
})

test_that("template_texts holds the title and the description of each template", {
  for (file in c(
    "tool.R",
    "resource.R",
    "prompt.R",
    "app.R",
    "widget-page.R"
  )) {
    block <- roxygen2::parse_file(
      system.file(
        "templates",
        file,
        package = "mordew"
      ),
      env = NULL
    )[[1]]
    expect_contains(
      template_texts,
      gsub(
        "\\s+",
        " ",
        c(
          roxygen2::block_get_tag_value(
            block,
            "title"
          ),
          roxygen2::block_get_tag_value(
            block,
            "description"
          )
        )
      )
    )
  }
})
