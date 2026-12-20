test_that("call_matches() accepts the expected tool", {
  expect_true(
    call_matches(
      tool_call(
        "fastest_runs",
        n = 5
      ),
      tool_call(
        "fastest_runs",
        n = 5
      )
    )
  )
})

test_that("call_matches() rejects another tool", {
  expect_false(
    call_matches(
      tool_call(
        "fastest_runs",
        n = 5
      ),
      tool_call(
        "longest_runs",
        n = 5
      )
    )
  )
})

test_that("call_matches() rejects other arguments", {
  expect_false(
    call_matches(
      tool_call(
        "fastest_runs",
        n = 5
      ),
      tool_call(
        "fastest_runs",
        n = 3
      )
    )
  )
})

test_that("call_matches() accepts a number read from JSON as an integer", {
  expect_true(
    call_matches(
      tool_call(
        "fastest_runs",
        n = 5
      ),
      list(
        tool = "fastest_runs",
        args = jsonlite::fromJSON(
          '{"n": 5}',
          simplifyVector = FALSE
        )
      )
    )
  )
})

test_that("call_matches() accepts a round number read from JSON as an integer, alone or in an array", {
  expect_true(
    call_matches(
      tool_call(
        "longest_runs",
        distance = 1e5,
        distances = c(
          1e5,
          2e5
        )
      ),
      list(
        tool = "longest_runs",
        args = jsonlite::fromJSON(
          '{"distance": 100000, "distances": [100000, 200000]}',
          simplifyVector = FALSE
        )
      )
    )
  )
})

test_that("call_matches() ignores the order of the arguments", {
  expect_true(
    call_matches(
      tool_call(
        "fastest_runs",
        n = 3,
        type = "interval"
      ),
      tool_call(
        "fastest_runs",
        type = "interval",
        n = 3
      )
    )
  )
})

test_that("call_matches() accepts part of a partial() argument", {
  expect_true(
    call_matches(
      tool_call(
        "get_race",
        name = partial(
          "Trail des Monts"
        )
      ),
      tool_call(
        "get_race",
        name = "monts"
      )
    )
  )
})

test_that("call_matches() rejects a value that is not part of a partial() argument", {
  expect_false(
    call_matches(
      tool_call(
        "get_race",
        name = partial(
          "Trail des Monts"
        )
      ),
      tool_call(
        "get_race",
        name = "lacs"
      )
    )
  )
})

test_that("call_matches() rejects an empty value for a partial() argument", {
  expect_false(
    call_matches(
      tool_call(
        "get_race",
        name = partial(
          "Trail des Monts"
        )
      ),
      tool_call(
        "get_race",
        name = ""
      )
    )
  )
})

test_that("call_matches() rejects a value that is not one string for a partial() argument", {
  for (name in list(list("a", "b"), NULL, 5)) {
    expect_false(
      call_matches(
        tool_call(
          "get_race",
          name = partial(
            "Trail des Monts"
          )
        ),
        list(
          tool = "get_race",
          args = list(
            name = name
          )
        )
      )
    )
  }
})

test_that("call_matches() compares the values with their type and their keys", {
  matches <- function(expected, actual) {
    call_matches(
      tool_call(
        "get_runs",
        x = expected
      ),
      tool_call(
        "get_runs",
        x = actual
      )
    )
  }

  expect_identical(
    c(
      matches(
        "2024",
        2024
      ),
      matches(
        "TRUE",
        TRUE
      ),
      matches(
        100000,
        100000L
      ),
      matches(
        list(
          a = 1,
          b = 2
        ),
        list(
          x = 1,
          y = 2
        )
      ),
      matches(
        list(
          a = 1,
          b = 2
        ),
        list(
          b = 2,
          a = 1
        )
      ),
      matches(
        1e15,
        1e15 + 1
      ),
      matches(
        c(
          "road",
          "trail"
        ),
        list(
          "road",
          "trail"
        )
      )
    ),
    c(
      FALSE,
      FALSE,
      TRUE,
      FALSE,
      TRUE,
      FALSE,
      TRUE
    )
  )
})
