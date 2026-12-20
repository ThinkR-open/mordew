test_that("extreme_values() gives empty, huge and hostile strings for a free string", {
  expect_identical(
    extreme_values(
      type_string()$schema
    ),
    list(
      "",
      strrep(
        "a",
        1e5
      ),
      "caf\u00e9 \u2615",
      "a\nb",
      "'\"",
      "../../etc/passwd"
    )
  )
})

test_that("extreme_values() keeps the strings the pattern accepts", {
  expect_identical(
    extreme_values(
      type_string(
        pattern = "^[a-z]+$"
      )$schema
    ),
    list(
      strrep(
        "a",
        1e5
      )
    )
  )
})

test_that("extreme_values() gives nothing for an enum or a boolean", {
  expect_length(
    extreme_values(
      type_enum(
        c(
          "road",
          "trail"
        )
      )$schema
    ),
    0
  )
  expect_length(
    extreme_values(
      type_boolean()$schema
    ),
    0
  )
})

test_that("extreme_values() gives the largest integers an unbounded schema accepts", {
  expect_identical(
    extreme_values(
      type_integer()$schema
    ),
    list(
      .Machine$integer.max,
      -.Machine$integer.max,
      0L,
      -1L
    )
  )
})

test_that("extreme_values() gives the bounds of a bounded integer", {
  expect_identical(
    extreme_values(
      type_integer(
        min = 1,
        max = 50
      )$schema
    ),
    list(
      1,
      50
    )
  )
})

test_that("extreme_values() gives the largest numbers within the bounds", {
  expect_identical(
    extreme_values(
      type_number(
        min = 0
      )$schema
    ),
    list(
      0,
      1.79769313486231e308
    )
  )
})

test_that("extreme_values() gives the strings at the bounds of their length", {
  expect_identical(
    extreme_values(
      type_string(
        min_length = 2,
        max_length = 5
      )$schema
    ),
    list(
      "aa",
      "aaaaa",
      "a\nb",
      "'\""
    )
  )
})

test_that("extreme_values() gives the extremes of a format", {
  expect_identical(
    lapply(
      c(
        "date",
        "date-time",
        "email",
        "uri"
      ),
      function(format) {
        extreme_values(
          type_string(
            format = format
          )$schema
        )
      }
    ),
    list(
      list(
        "0001-01-01",
        "9999-12-31"
      ),
      list(
        "0001-01-01T00:00:00Z",
        "9999-12-31T23:59:59Z"
      ),
      list(
        "a@b"
      ),
      list(
        "a:b"
      )
    )
  )
})
