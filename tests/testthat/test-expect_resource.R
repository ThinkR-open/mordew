test_that("expect_resource() passes on a resource that is read", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_success(
    expect_resource(
      "runlog://surfaces",
      package = "runlog"
    )
  )
})

test_that("expect_resource() passes on a text that matches", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_success(
    expect_resource(
      "runlog://surfaces",
      regexp = "trail",
      package = "runlog"
    )
  )
})

test_that("expect_resource() fails on a text that does not match", {
  skip_if_not_installed(
    "processx"
  )
  local_dev_package()

  expect_failure(
    expect_resource(
      "runlog://surfaces",
      regexp = "mud",
      package = "runlog"
    ),
    "The text of resource `runlog://surfaces` does not match `mud`:\nroad, trail, track"
  )
})

test_that("expect_resource() fails on a resource without text", {
  local_mocked_bindings(
    read_resource = function(
      ...
    ) {
      list(
        contents = list(
          list(
            uri = "runlog://chart",
            blob = "iVBORw=="
          )
        )
      )
    }
  )

  expect_failure(
    expect_resource(
      "runlog://chart",
      regexp = "trail",
      package = "runlog"
    ),
    "Resource `runlog://chart` has no text to match: its contents are blobs.",
    fixed = TRUE
  )
})

test_that("expect_resource() looks at every text of the resource", {
  local_mocked_bindings(
    read_resource = function(
      ...
    ) {
      list(
        contents = list(
          list(
            uri = "runlog://a",
            text = "road"
          ),
          list(
            uri = "runlog://b",
            text = "trail"
          )
        )
      )
    }
  )

  expect_success(
    expect_resource(
      "runlog://runs",
      regexp = "trail",
      package = "runlog"
    )
  )
})
