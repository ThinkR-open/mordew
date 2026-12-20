test_that("content_text() makes a text block, one element per line", {
  expect_equal(
    unclass(
      content_text(
        c(
          "road",
          "trail"
        )
      )
    ),
    list(
      type = "text",
      text = "road\ntrail"
    )
  )
})

test_that("content_annotations() tells the audience, the priority and the last change", {
  expect_equal(
    unclass(
      content_text(
        "road",
        annotations = content_annotations(
          audience = "user",
          priority = 0.5,
          last_modified = as.POSIXct(
            "2025-01-12 15:00:58",
            tz = "UTC"
          )
        )
      )
    )$annotations,
    list(
      audience = list(
        "user"
      ),
      priority = 0.5,
      lastModified = "2025-01-12T15:00:58Z"
    )
  )
})

test_that("content_annotations() refuses what the specification does not allow", {
  expect_error(
    content_annotations(
      audience = "model"
    ),
    "The audience is user, assistant or both, not `model`.",
    fixed = TRUE
  )
  expect_error(
    content_annotations(
      priority = 2
    ),
    "The priority is a number from 0 to 1, not `2`.",
    fixed = TRUE
  )
})

test_that("content_image() makes an image block from a file or a plot", {
  path <- withr::local_tempfile(
    fileext = ".png"
  )
  grDevices::png(
    path
  )
  graphics::plot(
    1:3
  )
  grDevices::dev.off()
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
    unclass(
      content_image(
        path
      )
    ),
    list(
      type = "image",
      data = base64(
        readBin(
          path,
          "raw",
          file.size(
            path
          )
        )
      ),
      mimeType = "image/png"
    )
  )
  expect_equal(
    unclass(
      content_image(
        plot
      )
    ),
    image_content(
      plot
    )[[1]]
  )
})

test_that("content_audio() makes an audio block, its MIME type from the file or given", {
  wav <- withr::local_tempfile(
    fileext = ".wav"
  )
  writeBin(
    as.raw(
      1:4
    ),
    wav
  )
  raw <- withr::local_tempfile(
    fileext = ".bin"
  )
  writeBin(
    as.raw(
      1:4
    ),
    raw
  )

  expect_equal(
    unclass(
      content_audio(
        wav
      )
    ),
    list(
      type = "audio",
      data = "AQIDBA==",
      mimeType = "audio/wav"
    )
  )
  expect_equal(
    content_audio(
      raw,
      mime_type = "audio/ogg"
    )$mimeType,
    "audio/ogg"
  )
  expect_error(
    content_audio(
      raw
    ),
    "Give the MIME type of `",
    fixed = TRUE
  )
})

test_that("content_resource_link() makes a link to a resource", {
  expect_equal(
    unclass(
      content_resource_link(
        "runlog://runs/2024",
        "runs",
        description = "The runs of 2024.",
        mime_type = "text/plain",
        size = 1024
      )
    ),
    list(
      type = "resource_link",
      uri = "runlog://runs/2024",
      name = "runs",
      description = "The runs of 2024.",
      mimeType = "text/plain",
      size = 1024
    )
  )
})

test_that("content_resource() embeds a resource as text or as a blob", {
  expect_equal(
    unclass(
      content_resource(
        "runlog://surfaces",
        text = "road",
        mime_type = "text/plain"
      )
    ),
    list(
      type = "resource",
      resource = list(
        uri = "runlog://surfaces",
        mimeType = "text/plain",
        text = "road"
      )
    )
  )
  expect_equal(
    content_resource(
      "runlog://track.gpx",
      blob = as.raw(
        1:4
      )
    )$resource,
    list(
      uri = "runlog://track.gpx",
      blob = "AQIDBA=="
    )
  )
  expect_error(
    content_resource(
      "runlog://surfaces"
    ),
    "Give `text` or `blob`, not both nor neither.",
    fixed = TRUE
  )
})

test_that("tool_result() sends the content blocks of a content tool", {
  expect_equal(
    tool_result(
      list(
        content_text(
          "Runs of 2024"
        ),
        content_resource_link(
          "runlog://runs/2024",
          "runs"
        )
      ),
      "content"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "Runs of 2024"
        ),
        list(
          type = "resource_link",
          uri = "runlog://runs/2024",
          name = "runs"
        )
      )
    )
  )
  expect_true(
    tool_result(
      list(
        "Runs of 2024"
      ),
      "content"
    )$isError
  )
})

test_that("content blocks refuse an argument they cannot send, and name it", {
  path <- withr::local_tempfile(
    fileext = ".wav"
  )
  writeBin(
    raw(
      4
    ),
    path
  )

  expect_error(
    content_resource_link(
      NULL,
      "runs"
    ),
    "`uri` must be a string.",
    fixed = TRUE
  )
  expect_error(
    content_resource_link(
      "runlog://runs",
      1
    ),
    "`name` must be a string.",
    fixed = TRUE
  )
  for (last_modified in list(
    1700000000,
    "yesterday"
  )) {
    expect_error(
      content_annotations(
        last_modified = last_modified
      ),
      "`last_modified` must be a date-time, a Date or an ISO 8601 string.",
      fixed = TRUE
    )
  }
  for (annotations in list(
    list(
      foo = "bar"
    ),
    "user"
  )) {
    expect_error(
      content_text(
        "road",
        annotations = annotations
      ),
      "`annotations` must be made by content_annotations().",
      fixed = TRUE
    )
  }
  expect_error(
    content_audio(
      c(
        path,
        path
      )
    ),
    "`path` must be the path of an existing file.",
    fixed = TRUE
  )
  expect_error(
    content_image(
      "/nonexistent/x.png"
    ),
    "`x` must be a plot or the path of an existing file.",
    fixed = TRUE
  )
  expect_error(
    content_text(
      NA
    ),
    "`text` must not hold NA.",
    fixed = TRUE
  )
})

test_that("content_annotations() writes a Date as its midnight, and takes an ISO 8601 string", {
  expect_identical(
    c(
      content_annotations(
        last_modified = as.Date(
          "2026-12-19"
        )
      )$lastModified,
      content_annotations(
        last_modified = "2026-12-19T10:00:00Z"
      )$lastModified
    ),
    c(
      "2026-12-19T00:00:00Z",
      "2026-12-19T10:00:00Z"
    )
  )
})

test_that("tool_result() takes one content block where it takes a list of them", {
  expect_equal(
    tool_result(
      content_text(
        "Runs of 2024"
      ),
      "content"
    ),
    list(
      content = list(
        list(
          type = "text",
          text = "Runs of 2024"
        )
      )
    )
  )
})

test_that("content_image() and content_resource() encode in base64 on one line", {
  bytes <- as.raw(
    rep(
      1:250,
      8
    )
  )
  path <- withr::local_tempfile(
    fileext = ".png"
  )
  writeBin(
    bytes,
    path
  )

  expect_no_match(
    content_image(
      path
    )$data,
    "\n",
    fixed = TRUE
  )
  expect_no_match(
    content_resource(
      "file:///runs.bin",
      blob = bytes
    )$resource$blob,
    "\n",
    fixed = TRUE
  )
})

test_that("content_annotations() refuses a priority that is not a number from 0 to 1, a missing one included", {
  expect_error(
    content_annotations(
      priority = NA_real_
    ),
    "The priority is a number from 0 to 1, not `NA`.",
    fixed = TRUE
  )
})
