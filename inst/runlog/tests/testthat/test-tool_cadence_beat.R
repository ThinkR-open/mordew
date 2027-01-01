test_that("cadence_beat answers with a sound", {
  skip_on_cran()
  result <- mordew::call_tool(
    "cadence_beat",
    list(
      steps = 180
    )
  )
  expect_identical(
    result$content[[1]]$type,
    "audio"
  )
  expect_identical(
    result$content[[1]]$mimeType,
    "audio/wav"
  )
})
