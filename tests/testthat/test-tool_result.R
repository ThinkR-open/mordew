test_that("tool_result() writes a text that is not UTF-8 with its bytes shown, error or not", {
  expect_identical(
    list(
      tool_result(
        simpleError(
          "caf\xe9 bad"
        ),
        "text"
      ),
      tool_result(
        "caf\xe9",
        "text"
      )$content[[1]]$text
    ),
    list(
      list(
        content = list(
          list(
            type = "text",
            text = "caf<e9> bad"
          )
        ),
        isError = TRUE
      ),
      "caf<e9>"
    )
  )
})

test_that("tool_result() converts a text declared Latin-1 to UTF-8", {
  text <- "caf\xe9"
  Encoding(text) <- "latin1"

  expect_identical(
    tool_result(
      text,
      "text"
    )$content[[1]]$text,
    "café"
  )
})

test_that("tool_result() sends one text for an error, whatever its message", {
  error <- function(message) {
    structure(
      class = c(
        "error",
        "condition"
      ),
      list(
        message = message,
        call = NULL
      )
    )
  }

  expect_identical(
    vapply(
      list(
        error(
          ""
        ),
        error(
          NULL
        ),
        error(
          c(
            "Bad",
            "input."
          )
        )
      ),
      function(condition) {
        tool_result(
          condition,
          "text"
        )$content[[1]]$text
      },
      ""
    ),
    c(
      "The tool failed without saying why.",
      "The tool failed without saying why.",
      "Bad\ninput."
    )
  )
})

test_that("tool_result() sends a text value as text content", {
  expect_equal(
    tool_result(
      "12 runs on trail in 2023.",
      "text"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "12 runs on trail in 2023."
        )
      )
    )
  )
})

test_that("tool_result() sends a character vector as one text, one element per line", {
  expect_equal(
    tool_result(
      c(
        "first",
        "second"
      ),
      "text"
    )$content[[1]]$text,
    "first\nsecond"
  )
  expect_equal(
    tool_result(
      character(0),
      "text"
    )$content[[1]]$text,
    ""
  )
})

test_that("tool_result() sends an error as an isError result", {
  expect_equal(
    tool_result(
      simpleError(
        "Missing argument `surface`."
      ),
      "text"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "Missing argument `surface`."
        )
      ),
      isError = TRUE
    )
  )
})

test_that("tool_result() rejects a value that does not match @mcpReturns", {
  expect_equal(
    tool_result(
      data.frame(
        runs = 12
      ),
      "text"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "The tool declares @mcpReturns text, but returned class data.frame."
        )
      ),
      isError = TRUE
    )
  )
})

test_that("tool_result() sends a list as JSON text content", {
  expect_equal(
    tool_result(
      list(
        runs = 12L,
        pace = 5.123456,
        years = c(
          2023,
          NA
        ),
        note = NULL
      ),
      "json"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "{\"runs\":12,\"pace\":5.123456,\"years\":[2023,null],\"note\":null}"
        )
      )
    )
  )
})

test_that("tool_result() rejects a data frame for @mcpReturns json", {
  expect_true(
    tool_result(
      data.frame(
        runs = 12
      ),
      "json"
    )$isError
  )
})

test_that("tool_result() sends a data frame as a markdown table", {
  expect_equal(
    tool_result(
      data.frame(
        surface = c(
          "road",
          "trail"
        ),
        runs = c(
          12L,
          3L
        )
      ),
      "table"
    )$content[[1]]$text,
    paste(
      "Rows: 2. Columns: 2.",
      "",
      "| surface | runs |",
      "| --- | --- |",
      "| road | 12 |",
      "| trail | 3 |",
      sep = "\n"
    )
  )
})

test_that("tool_result() writes the cells of a table in full: numbers, matrices, times and line breaks", {
  table <- data.frame(
    km = c(
      100000,
      1e15
    ),
    note = c(
      "fast\r\nflat",
      "slow"
    )
  )
  table$split <- matrix(
    c(
      1,
      2,
      3,
      4
    ),
    2
  )
  table$start <- as.POSIXct(
    c(
      "2024-01-02 00:00:00",
      "2024-01-02 10:00:00"
    ),
    tz = "UTC"
  )

  expect_equal(
    tool_result(
      table,
      "table"
    )$content[[1]]$text,
    paste(
      "Rows: 2. Columns: 4.",
      "",
      "| km | note | split | start |",
      "| --- | --- | --- | --- |",
      "| 100000 | fast flat | 1, 3 | 2024-01-02 00:00:00 UTC |",
      "| 1000000000000000 | slow | 2, 4 | 2024-01-02 10:00:00 UTC |",
      sep = "\n"
    )
  )
})

test_that("tool_result() says how to record a plot that it finds empty", {
  grDevices::pdf(
    NULL
  )
  graphics::plot(
    1:3
  )
  empty <- grDevices::recordPlot()
  grDevices::dev.off()

  expect_error(
    tool_result(
      empty,
      "image"
    ),
    "The plot is empty: call grDevices::dev.control(\"enable\") before drawing it, then grDevices::recordPlot().",
    fixed = TRUE
  )
})

test_that("tool_result() truncates a table to its row limit", {
  expect_equal(
    tool_result(
      data.frame(
        runs = 1:3
      ),
      "table",
      rows = 2
    )$content[[1]]$text,
    paste(
      "Rows: 3 (first 2 shown). Columns: 1.",
      "",
      "| runs |",
      "| --- |",
      "| 1 |",
      "| 2 |",
      sep = "\n"
    )
  )
})

test_that("tool_result() truncates a table to 50 rows without a row limit", {
  expect_match(
    tool_result(
      data.frame(
        runs = 1:51
      ),
      "table",
      rows = NULL
    )$content[[1]]$text,
    "Rows: 51 (first 50 shown).",
    fixed = TRUE
  )
})

test_that("tool_result() escapes pipes in table cells", {
  expect_equal(
    tool_result(
      data.frame(
        note = "a|b"
      ),
      "table"
    )$content[[1]]$text,
    paste(
      "Rows: 1. Columns: 1.",
      "",
      "| note |",
      "| --- |",
      "| a\\|b |",
      sep = "\n"
    )
  )
})

test_that("tool_result() escapes pipes in column names and newlines in table cells", {
  expect_equal(
    tool_result(
      data.frame(
        `a|b` = "x\ny",
        check.names = FALSE
      ),
      "table"
    )$content[[1]]$text,
    paste(
      "Rows: 1. Columns: 1.",
      "",
      "| a\\|b |",
      "| --- |",
      "| x y |",
      sep = "\n"
    )
  )
})

test_that("tool_result() keeps the rows of a table with paste() argument names as columns", {
  expect_equal(
    tool_result(
      data.frame(
        sep = 1:2,
        collapse = c(
          "x",
          "y"
        )
      ),
      "table"
    )$content[[1]]$text,
    paste(
      "Rows: 2. Columns: 2.",
      "",
      "| sep | collapse |",
      "| --- | --- |",
      "| 1 | x |",
      "| 2 | y |",
      sep = "\n"
    )
  )
})

test_that("tool_result() sends a recorded plot as an 800x600 PNG at 96 dpi", {
  grDevices::pdf(
    NULL
  )
  grDevices::dev.control(
    "enable"
  )
  graphics::plot(
    1:3
  )
  plot <- grDevices::recordPlot()
  grDevices::dev.off()
  expect_equal(
    tool_result(
      plot,
      "image"
    )$content,
    list(
      list(
        type = "image",
        data = reference_png(
          function() {
            grDevices::replayPlot(
              plot
            )
          }
        ),
        mimeType = "image/png"
      )
    )
  )
})

test_that("tool_result() sends a ggplot as an 800x600 PNG at 96 dpi", {
  skip_if_not_installed(
    "ggplot2"
  )
  plot <- ggplot2::ggplot(
    data.frame(
      x = 1:3,
      y = 1:3
    ),
    ggplot2::aes(
      x,
      y
    )
  ) +
    ggplot2::geom_point()
  expect_equal(
    tool_result(
      plot,
      "image"
    )$content[[1]]$data,
    reference_png(
      function() {
        print(
          plot
        )
      }
    )
  )
})

test_that("tool_result() closes the PNG device when a plot fails", {
  skip_if_not_installed(
    "ggplot2"
  )
  devices <- grDevices::dev.list()
  plot <- ggplot2::ggplot(
    data.frame(
      x = 1:3
    ),
    ggplot2::aes(
      x,
      missing_column
    )
  ) +
    ggplot2::geom_point()
  expect_error(
    tool_result(
      plot,
      "image"
    ),
    "missing_column"
  )
  expect_equal(
    grDevices::dev.list(),
    devices
  )
})

totals_schema <- type_object(
  runs = type_integer(),
  distance = type_number()
)$schema

test_that("tool_result() sends a structured result, with its JSON as text", {
  expect_equal(
    tool_result(
      list(
        runs = 12L,
        distance = 84.5
      ),
      "json",
      output = totals_schema
    ),
    list(
      content = list(
        list(
          type = "text",
          text = '{"runs":12,"distance":84.5}'
        )
      ),
      structuredContent = list(
        runs = 12L,
        distance = 84.5
      )
    )
  )
})

test_that("tool_result() answers a result that does not match the output schema with an error result", {
  expect_equal(
    tool_result(
      list(
        runs = "twelve",
        distance = 84.5
      ),
      "json",
      output = totals_schema
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "The tool returned a result that does not match its output schema: Field `runs` must be of type integer."
        )
      ),
      isError = TRUE
    )
  )
})


test_that("tool_result() strips terminal colours and control characters from text", {
  expect_identical(
    tool_result(
      "\033[31mNo runs\033[39m today\a.\n\tTry tomorrow.",
      "text"
    )$content[[1]]$text,
    "No runs today.\n\tTry tomorrow."
  )
})

test_that("tool_result() answers a result that is not an object with an error result", {
  surface_schema <- type_object(
    surface = type_string(
      required = FALSE
    )
  )$schema

  for (value in list(list(), list(1, 2))) {
    expect_identical(
      tool_result(
        value,
        "json",
        output = surface_schema
      ),
      list(
        content = list(
          list(
            type = "text",
            text = "The tool returned a result that does not match its output schema: The result must be an object."
          )
        ),
        isError = TRUE
      )
    )
  }
})

test_that("base64() encodes on one line", {
  bytes <- as.raw(
    rep(
      1:250,
      8
    )
  )
  encoded <- base64(
    bytes
  )

  expect_no_match(
    encoded,
    "\n",
    fixed = TRUE
  )
  expect_identical(
    jsonlite::base64_dec(
      encoded
    ),
    bytes
  )
})

test_that("tool_result() cleans the strings of a JSON result, structured content included", {
  result <- tool_result(
    list(
      a = "x\033[31mred\033[0m\001",
      b = list(
        c = "\033[1mbold"
      )
    ),
    "json",
    output = type_object(
      a = type_string(),
      b = type_object(
        c = type_string()
      )
    )$schema
  )

  expect_identical(
    list(
      result$content[[1]]$text,
      result$structuredContent
    ),
    list(
      '{"a":"xred","b":{"c":"bold"}}',
      list(
        a = "xred",
        b = list(
          c = "bold"
        )
      )
    )
  )
})
