local_widget_files <- function(
  env = parent.frame()
) {
  dir <- withr::local_tempdir(
    .local_envir = env
  )
  writeLines(
    "window.runchart = 1;",
    file.path(
      dir,
      "runchart.js"
    )
  )
  writeLines(
    c(
      ".chart { background: url(\"dot.png\"); }",
      ".logo { background: url(https://runlog.example/logo.png); }"
    ),
    file.path(
      dir,
      "runchart.css"
    )
  )
  writeBin(
    as.raw(
      c(
        0x89,
        0x50,
        0x4e,
        0x47
      )
    ),
    file.path(
      dir,
      "dot.png"
    )
  )
  dir
}

test_that("widget_parts() names the file of a dependency that is missing or not UTF-8, and refuses NULL", {
  dir <- local_widget_files()
  writeBin(
    charToRaw(
      "var caf\xe9 = 1;"
    ),
    file.path(
      dir,
      "latin.js"
    )
  )
  widget <- function(script) {
    htmltools::attachDependencies(
      htmltools::div(),
      htmltools::htmlDependency(
        "runchart",
        "1.0.0",
        src = c(
          file = dir
        ),
        script = script
      )
    )
  }

  expect_error(
    widget_parts(
      widget(
        "missing.js"
      )
    ),
    "The dependency `runchart` of the widget has no file `missing.js`.",
    fixed = TRUE
  )
  expect_error(
    widget_parts(
      widget(
        "latin.js"
      )
    ),
    "The file `latin.js` of a widget is not UTF-8.",
    fixed = TRUE
  )
  expect_error(
    widget_parts(
      NULL
    ),
    "A widget function returns an htmlwidget or HTML tags, not NULL.",
    fixed = TRUE
  )
})

test_that("embed_style() embeds every form of url() and @import, and logs a file it does not find", {
  dir <- local_widget_files()
  dot <- base64(
    as.raw(
      c(
        0x89,
        0x50,
        0x4e,
        0x47
      )
    )
  )
  file.copy(
    file.path(
      dir,
      "dot.png"
    ),
    file.path(
      dir,
      c(
        "my dot.png",
        "icons.svg",
        "font.otf"
      )
    )
  )
  writeLines(
    ".other { color: red; }",
    file.path(
      dir,
      "other.css"
    )
  )
  writeLines(
    c(
      "@import url(\"other.css\");",
      "@import \"other.css\";",
      "@import url(\"https://fonts.example/run.css\");",
      ".a { background: url( \"dot.png\" ); }",
      ".b { background: url(my%20dot.png); }",
      ".c { mask: url(icons.svg#mask); }",
      "@font-face { src: url(font.otf); }",
      ".d { background: url(gone.png); }"
    ),
    file.path(
      dir,
      "forms.css"
    )
  )
  socket <- local_worker_call(
    progress = FALSE
  )

  expect_identical(
    strsplit(
      embed_style(
        file.path(
          dir,
          "forms.css"
        )
      ),
      "\n"
    )[[1]],
    c(
      ".other { color: red; }",
      ".other { color: red; }",
      "@import url(\"https://fonts.example/run.css\");",
      paste0(
        ".a { background: url(\"data:image/png;base64,",
        dot,
        "\"); }"
      ),
      paste0(
        ".b { background: url(\"data:image/png;base64,",
        dot,
        "\"); }"
      ),
      paste0(
        ".c { mask: url(\"data:image/svg+xml;base64,",
        dot,
        "#mask\"); }"
      ),
      paste0(
        "@font-face { src: url(\"data:font/otf;base64,",
        dot,
        "\"); }"
      ),
      ".d { background: url(gone.png); }"
    )
  )
  expect_identical(
    received(
      socket
    ),
    '{"key":"k1","method":"notifications/message","params":{"level":"warning","logger":"runlog","data":"The style `forms.css` of a widget names `gone.png`, which is not found."}}'
  )
})

test_that("widget_parts() refuses the fields of a dependency that the page of a widget cannot take, and names them", {
  dir <- local_widget_files()
  widget <- function(...) {
    htmltools::attachDependencies(
      htmltools::div(),
      htmltools::htmlDependency(
        "runchart",
        "1.0.0",
        src = c(
          file = dir
        ),
        ...
      )
    )
  }
  cases <- list(
    list(
      widget(
        script = "runchart.js",
        head = "<meta name=\"x\">"
      ),
      "head"
    ),
    list(
      widget(
        script = "runchart.js",
        attachment = "dot.png"
      ),
      "attachment"
    ),
    list(
      widget(
        script = list(
          src = "runchart.js",
          type = "module"
        )
      ),
      "a script of type module"
    )
  )

  for (case in cases) {
    expect_error(
      widget_parts(
        case[[1]]
      ),
      paste0(
        "The dependency `runchart` of the widget has ",
        case[[2]],
        ", which the page of a widget cannot take."
      ),
      fixed = TRUE
    )
  }
  expect_no_error(
    widget_parts(
      widget(
        script = list(
          src = "runchart.js",
          defer = NA
        )
      )
    )
  )
})

test_that("widget_parts() embeds the scripts and the styles of a widget, with the files they use", {
  dir <- local_widget_files()
  chart <- htmltools::attachDependencies(
    htmltools::div(
      id = "chart"
    ),
    htmltools::htmlDependency(
      "runchart",
      "1.0.0",
      src = c(
        file = dir
      ),
      script = "runchart.js",
      stylesheet = "runchart.css"
    )
  )

  expect_identical(
    widget_parts(
      chart
    ),
    list(
      dependencies = list(
        list(
          name = "runchart",
          version = "1.0.0",
          scripts = list(
            "window.runchart = 1;"
          ),
          styles = list(
            paste0(
              ".chart { background: url(\"data:image/png;base64,iVBORw==\"); }\n",
              ".logo { background: url(https://runlog.example/logo.png); }"
            )
          )
        )
      ),
      html = "<div id=\"chart\"></div>"
    )
  )
})

test_that("embed_url() writes the data URL of a file on one line", {
  dir <- withr::local_tempdir()
  writeBin(
    as.raw(
      rep(
        1:250,
        8
      )
    ),
    file.path(
      dir,
      "tile.png"
    )
  )

  expect_no_match(
    embed_url(
      "url(tile.png)",
      dir
    ),
    "\n",
    fixed = TRUE
  )
})

test_that("file_type() gives the MIME type of a file a style uses, by its extension", {
  expect_identical(
    file_type(
      "fonts/icons.WOFF2"
    ),
    "font/woff2"
  )
  expect_identical(
    file_type(
      "paper.webp"
    ),
    "image/webp"
  )
  expect_identical(
    file_type(
      "cursor.cur"
    ),
    "application/octet-stream"
  )
})

test_that("a tool with @mcpWidget sends the widget of its result in _meta, to a client that declared MCP Apps, and its result alone when the widget fails", {
  dir <- local_widget_files()
  socket <- local_worker_call(
    progress = FALSE
  )
  the$inputs <- list(
    client = list(
      extensions = list(
        "io.modelcontextprotocol/ui" = list(
          mimeTypes = list(
            "text/html;profile=mcp-app"
          )
        )
      )
    )
  )
  withr::defer(
    the$inputs <- NULL
  )
  totals <- function() {
    "Totals of 2025"
  }
  plot_totals <- function(value) {
    htmltools::attachDependencies(
      htmltools::div(
        value
      ),
      htmltools::htmlDependency(
        "runchart",
        "1.0.0",
        src = c(
          file = dir
        ),
        script = "runchart.js"
      )
    )
  }
  call <- function(widget) {
    handle_message(
      list(
        jsonrpc = "2.0",
        id = 1,
        method = "tools/call",
        params = list(
          name = "totals"
        )
      ),
      entries = list(
        registry = list(
          totals = list(
            fun = "totals",
            tool = list(
              name = "totals",
              inputSchema = list(
                type = "object",
                properties = empty_object()
              )
            ),
            returns = "text",
            widget = widget
          )
        ),
        envir = environment()
      )
    )$result
  }

  expect_identical(
    call(
      "plot_totals"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "Totals of 2025"
        )
      ),
      `_meta` = list(
        "mordew/widget" = widget_parts(
          plot_totals(
            "Totals of 2025"
          )
        )
      )
    )
  )
  expect_identical(
    call(
      "stop"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "Totals of 2025"
        )
      )
    )
  )
  expect_identical(
    received(
      socket
    ),
    '{"key":"k1","method":"notifications/message","params":{"level":"error","logger":"runlog","data":"The widget `stop` failed: Totals of 2025"}}'
  )
  the$inputs <- NULL
  expect_null(
    call(
      "plot_totals"
    )[["_meta"]]
  )
})

test_that("widget_page() gives one HTML document that draws the widget of the tool result", {
  page <- widget_page()

  expect_length(
    page,
    1
  )
  expect_match(
    page,
    "^<!DOCTYPE html>"
  )
  expect_match(
    page,
    "mordew/widget",
    fixed = TRUE
  )
})

test_that("widget_page() sends the ui/initialize parameters of the MCP Apps schema", {
  expect_match(
    widget_page(),
    paste(
      "    params: {",
      '      protocolVersion: "2026-01-26",',
      '      appInfo: {name: "mordew-widget", version: "1.0.0"},',
      '      appCapabilities: {availableDisplayModes: ["inline"]}',
      "    }",
      sep = "\n"
    ),
    fixed = TRUE
  )
})

test_that("widget_page() writes the error of a refused ui/initialize in the console", {
  expect_match(
    widget_page(),
    paste(
      '    } else if (message.id === "mordew-initialize") {',
      '      console.error("The client refused ui/initialize", message.error);',
      sep = "\n"
    ),
    fixed = TRUE
  )
})

test_that("embed_dependency() reads the files of a dependency from its package", {
  expect_identical(
    embed_dependency(
      htmltools::htmlDependency(
        "htmltools-fill",
        "0.5.8",
        src = "fill",
        package = "htmltools",
        stylesheet = "fill.css"
      )
    )$styles,
    list(
      read_text(
        system.file(
          "fill",
          "fill.css",
          package = "htmltools"
        )
      )
    )
  )
})

test_that("embed_dependency() refuses a dependency that has no local files", {
  expect_error(
    embed_dependency(
      htmltools::htmlDependency(
        "chart-cdn",
        "1.0.0",
        src = c(
          href = "https://cdn.example.com/chart"
        ),
        script = "chart.js"
      )
    ),
    "The dependency `chart-cdn` of the widget has no local files: a widget is sent with its scripts and styles, read from files.",
    fixed = TRUE
  )
})

test_that("embed_dependency() reads the scripts and stylesheets given with their attributes", {
  dir <- withr::local_tempdir()
  for (file in c(
    "chart.js",
    "more.js",
    "chart.css"
  )) {
    writeLines(
      paste(
        "content of",
        file
      ),
      file.path(
        dir,
        file
      )
    )
  }

  expect_identical(
    embed_dependency(
      htmltools::htmlDependency(
        "chart",
        "1.0.0",
        src = dir,
        script = list(
          list(
            src = "chart.js",
            defer = NA
          ),
          "more.js"
        ),
        stylesheet = list(
          href = "chart.css"
        )
      )
    )[c(
      "scripts",
      "styles"
    )],
    list(
      scripts = list(
        "content of chart.js",
        "content of more.js"
      ),
      styles = list(
        "content of chart.css"
      )
    )
  )
})

test_that("embed_url() leaves the URL of a file that is not there as it is", {
  expect_identical(
    embed_url(
      "url(missing.png)",
      withr::local_tempdir()
    ),
    "url(missing.png)"
  )
})
