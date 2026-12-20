test_that("validate_arguments() rejects an unknown argument", {
  expect_identical(
    validate_arguments(
      list(
        surface = "road",
        speed = 12
      ),
      type_object(
        surface = type_string()
      )$schema
    ),
    "Unknown argument `speed`."
  )
})

test_that("validate_arguments() rejects a name given twice, at any depth", {
  schema <- type_object(
    n = type_integer(),
    o = type_object(
      a = type_integer()
    )
  )$schema

  expect_identical(
    c(
      validate_arguments(
        list(
          n = 1L,
          n = 2L,
          o = list(
            a = 1L
          )
        ),
        schema
      ),
      validate_arguments(
        list(
          n = 1L,
          o = list(
            a = 1L,
            a = "notint"
          )
        ),
        schema
      )
    ),
    c(
      "Repeated argument `n`.",
      "Repeated argument `o.a`."
    )
  )
})

test_that("validate_arguments() writes the bounds of a number in full", {
  expect_identical(
    validate_arguments(
      list(
        km = 200000
      ),
      type_object(
        km = type_number(
          max = 100000
        )
      )$schema
    ),
    "Argument `km` must be at most 100000."
  )
})

test_that("valid_format() refuses a time or an offset that does not exist", {
  expect_identical(
    vapply(
      c(
        "2024-01-02T99:99:99Z",
        "2024-01-02T03:04:05+99:99",
        "2024-01-02T24:00:00Z",
        "2024-01-02T23:59:60Z",
        "2024-01-02T03:04:05.123+05:30"
      ),
      valid_format,
      logical(1),
      "date-time",
      USE.NAMES = FALSE
    ),
    c(
      FALSE,
      FALSE,
      FALSE,
      TRUE,
      TRUE
    )
  )
})

test_that("validate_arguments() rejects a missing required argument", {
  expect_identical(
    validate_arguments(
      list(),
      type_object(
        surface = type_string()
      )$schema
    ),
    "Missing argument `surface`."
  )
})

test_that("validate_arguments() rejects a string argument of another type", {
  expect_identical(
    validate_arguments(
      list(
        surface = 12
      ),
      type_object(
        surface = type_string()
      )$schema
    ),
    "Argument `surface` must be of type string."
  )
})

test_that("validate_arguments() accepts an integer with a zero fractional part", {
  expect_null(
    validate_arguments(
      list(
        year = 2023.0
      ),
      type_object(
        year = type_integer()
      )$schema
    )
  )
})

test_that("validate_arguments() rejects a fractional number for an integer", {
  expect_identical(
    validate_arguments(
      list(
        year = 2023.5
      ),
      type_object(
        year = type_integer()
      )$schema
    ),
    "Argument `year` must be of type integer."
  )
})

test_that("validate_arguments() rejects a number argument of another type", {
  expect_identical(
    validate_arguments(
      list(
        distance = "10"
      ),
      type_object(
        distance = type_number()
      )$schema
    ),
    "Argument `distance` must be of type number."
  )
})

test_that("validate_arguments() rejects a boolean argument of another type", {
  expect_identical(
    validate_arguments(
      list(
        trail = "true"
      ),
      type_object(
        trail = type_boolean()
      )$schema
    ),
    "Argument `trail` must be of type boolean."
  )
})

test_that("validate_arguments() rejects an object for an array", {
  expect_identical(
    validate_arguments(
      list(
        surfaces = list(
          first = "road"
        )
      ),
      type_object(
        surfaces = type_array(
          type_string()
        )
      )$schema
    ),
    "Argument `surfaces` must be of type array."
  )
})

test_that("validate_arguments() rejects an array for an object", {
  expect_identical(
    validate_arguments(
      list(
        period = list(
          2023
        )
      ),
      type_object(
        period = type_object(
          year = type_integer()
        )
      )$schema
    ),
    "Argument `period` must be of type object."
  )
})

test_that("validate_arguments() rejects a value outside the enum", {
  expect_identical(
    validate_arguments(
      list(
        surface = "beach"
      ),
      type_object(
        surface = type_enum(
          c(
            "road",
            "trail",
            "track"
          )
        )
      )$schema
    ),
    "Argument `surface` must be one of: road, trail, track."
  )
})

test_that("validate_arguments() rejects a number too large for a double", {
  expect_identical(
    validate_arguments(
      jsonlite::parse_json(
        '{"distance": 1e999}'
      ),
      type_object(
        distance = type_number()
      )$schema
    ),
    "Argument `distance` must be of type number."
  )
})

test_that("validate_arguments() rejects a value under the minimum", {
  expect_identical(
    validate_arguments(
      list(
        year = 2010
      ),
      type_object(
        year = type_integer(
          min = 2015
        )
      )$schema
    ),
    "Argument `year` must be at least 2015."
  )
})

test_that("validate_arguments() rejects a value over the maximum", {
  expect_identical(
    validate_arguments(
      list(
        share = 1.5
      ),
      type_object(
        share = type_number(
          max = 1
        )
      )$schema
    ),
    "Argument `share` must be at most 1."
  )
})

test_that("validate_arguments() accepts the values at the bounds of their schema", {
  expect_null(
    validate_arguments(
      list(
        year = 2015,
        share = 1,
        code = "ab",
        name = "abc",
        count = .Machine$integer.max,
        started = "2025-01-31t07:30:00z"
      ),
      type_object(
        year = type_integer(
          min = 2015
        ),
        share = type_number(
          max = 1
        ),
        code = type_string(
          min_length = 2
        ),
        name = type_string(
          max_length = 3
        ),
        count = type_integer(),
        started = type_string(
          format = "date-time"
        )
      )$schema
    )
  )
})

test_that("validate_arguments() rejects a string not matching the pattern", {
  expect_identical(
    validate_arguments(
      list(
        zip = "7500"
      ),
      type_object(
        zip = type_string(
          pattern = "^[0-9]{5}$"
        )
      )$schema
    ),
    "Argument `zip` must match the pattern ^[0-9]{5}$."
  )
})

test_that("validate_arguments() reads the pattern as ECMA-262 does", {
  expect_null(
    validate_arguments(
      list(
        date = "2023-04-01"
      ),
      type_object(
        date = type_string(
          pattern = "^[\\d-]+$"
        )
      )$schema
    )
  )
})

test_that("validate_arguments() checks each item of an array", {
  expect_identical(
    validate_arguments(
      list(
        surfaces = list(
          "road",
          12
        )
      ),
      type_object(
        surfaces = type_array(
          type_string()
        )
      )$schema
    ),
    "Argument `surfaces[1]` must be of type string."
  )
})

test_that("validate_arguments() checks each field of a nested object", {
  expect_identical(
    validate_arguments(
      list(
        period = list(
          year = "2023"
        )
      ),
      type_object(
        period = type_object(
          year = type_integer()
        )
      )$schema
    ),
    "Argument `period.year` must be of type integer."
  )
})

test_that("validate_arguments() rejects a missing field of a nested object", {
  expect_identical(
    validate_arguments(
      list(
        period = list(
          month = 4
        )
      ),
      type_object(
        period = type_object(
          year = type_integer(),
          month = type_integer(
            required = FALSE
          )
        )
      )$schema
    ),
    "Missing argument `period.year`."
  )
})

test_that("validate_arguments() rejects an integer beyond the R integer range, and gives the range", {
  expect_identical(
    validate_arguments(
      list(
        steps = 3e9
      ),
      type_object(
        steps = type_integer()
      )$schema
    ),
    "Argument `steps` must be an integer between -2147483647 and 2147483647."
  )
})

test_that("validate_arguments() names the fields of a result when asked", {
  schema <- type_object(
    runs = type_integer(),
    distance = type_number()
  )$schema

  expect_identical(
    validate_arguments(
      list(
        runs = "twelve",
        distance = 84.5
      ),
      schema,
      "field"
    ),
    "Field `runs` must be of type integer."
  )
  expect_identical(
    validate_arguments(
      list(
        runs = 12
      ),
      schema,
      "field"
    ),
    "Missing field `distance`."
  )
})

validation_error <- function(
  value,
  type
) {
  validate_arguments(
    list(
      x = value
    ),
    type_object(
      x = type
    )$schema
  )
}

test_that("validate_arguments() rejects a string shorter or longer than its bounds", {
  expect_identical(
    c(
      validation_error(
        "a",
        type_string(
          min_length = 2
        )
      ),
      validation_error(
        "",
        type_string(
          min_length = 1
        )
      ),
      validation_error(
        "abcd",
        type_string(
          max_length = 3
        )
      )
    ),
    c(
      "Argument `x` must be at least 2 characters long.",
      "Argument `x` must be at least 1 character long.",
      "Argument `x` must be at most 3 characters long."
    )
  )
})

test_that("validate_arguments() checks the format of a string", {
  valid <- list(
    email = "runner@example.com",
    uri = "https://example.com/runs",
    date = "2025-01-31",
    "date-time" = "2025-01-31T07:30:00Z"
  )
  invalid <- list(
    email = "runner",
    uri = "example.com",
    date = "2025-02-30",
    "date-time" = "2025-01-31 07:30"
  )

  for (format in names(valid)) {
    expect_null(
      validation_error(
        valid[[format]],
        type_string(
          format = format
        )
      )
    )
    expect_identical(
      validation_error(
        invalid[[format]],
        type_string(
          format = format
        )
      ),
      paste0(
        "Argument `x` must be a valid ",
        format,
        "."
      )
    )
  }
})

test_that("validate_arguments() rejects a value outside the titled choices", {
  expect_identical(
    validation_error(
      "beach",
      type_enum(
        c(
          "road",
          "trail"
        ),
        titles = c(
          "Road",
          "Trail"
        )
      )
    ),
    "Argument `x` must be one of: road, trail."
  )
})

test_that("validate_arguments() checks the number of items of an array", {
  surfaces <- type_array(
    type_enum(
      c(
        "road",
        "trail"
      ),
      titles = c(
        "Road",
        "Trail"
      )
    ),
    min_items = 1,
    max_items = 1
  )

  expect_identical(
    c(
      validation_error(
        list(),
        surfaces
      ),
      validation_error(
        list(
          "road",
          "trail"
        ),
        surfaces
      ),
      validation_error(
        list(
          "beach"
        ),
        surfaces
      ),
      validation_error(
        list(
          1
        ),
        surfaces
      )
    ),
    c(
      "Argument `x` must have at least 1 item.",
      "Argument `x` must have at most 1 item.",
      "Argument `x[0]` must be one of: road, trail.",
      "Argument `x[0]` must be of type string."
    )
  )
})

test_that("validate_arguments() counts more than one item in the plural", {
  expect_identical(
    validation_error(
      list(),
      type_array(
        type_string(),
        min_items = 2
      )
    ),
    "Argument `x` must have at least 2 items."
  )
})
