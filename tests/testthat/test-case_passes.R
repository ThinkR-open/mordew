test_that("case_passes() finds the expected call among all the calls", {
  expect_true(
    case_passes(
      list(
        list(
          tool_call(
            "fastest_runs",
            n = 5
          )
        )
      ),
      list(
        tool_call(
          "get_runs",
          year = 2025
        ),
        tool_call(
          "fastest_runs",
          n = 5
        )
      )
    )
  )
})

test_that("case_passes() fails when no call is the expected one", {
  expect_false(
    case_passes(
      list(
        list(
          tool_call(
            "fastest_runs",
            n = 5
          )
        )
      ),
      list(
        tool_call(
          "longest_runs",
          n = 5
        )
      )
    )
  )
})

test_that("case_passes() accepts any of the answers", {
  expect_true(
    case_passes(
      list(
        list(
          tool_call(
            "summarise_runs",
            year = 2025
          )
        ),
        list(
          tool_call(
            "get_runs",
            year = 2025
          )
        )
      ),
      list(
        tool_call(
          "get_runs",
          year = 2025
        )
      )
    )
  )
})

test_that("case_passes() needs every call of an answer", {
  expect_false(
    case_passes(
      list(
        list(
          tool_call(
            "summarise_runs",
            year = 2024
          ),
          tool_call(
            "summarise_runs",
            year = 2025
          )
        )
      ),
      list(
        tool_call(
          "summarise_runs",
          year = 2024
        )
      )
    )
  )
})

test_that("case_passes() expects no call when there is no answer", {
  expect_true(
    case_passes(
      list(),
      list()
    )
  )
  expect_false(
    case_passes(
      list(),
      list(
        tool_call(
          "get_runs"
        )
      )
    )
  )
})

test_that("case_passes() takes an empty answer as no call expected, alone or among others", {
  called <- list(
    tool_call(
      "get_runs",
      year = 2025
    )
  )
  no_call_or_runs <- eval_case(
    "Hello!",
    list(),
    tool_call(
      "get_runs",
      year = 2025
    )
  )$answers

  expect_identical(
    c(
      case_passes(
        eval_case(
          "Hello!",
          list()
        )$answers,
        called
      ),
      case_passes(
        eval_case(
          "Hello!",
          list()
        )$answers,
        list()
      ),
      case_passes(
        no_call_or_runs,
        called
      ),
      case_passes(
        no_call_or_runs,
        list()
      )
    ),
    c(
      FALSE,
      TRUE,
      TRUE,
      TRUE
    )
  )
})

test_that("case_passes() needs one call for each expected call, even when two are the same", {
  twice <- list(
    list(
      tool_call(
        "get_runs",
        year = 2025
      ),
      tool_call(
        "get_runs",
        year = 2025
      )
    )
  )
  once <- list(
    tool_call(
      "get_runs",
      year = 2025
    )
  )

  expect_identical(
    c(
      case_passes(
        twice,
        once
      ),
      case_passes(
        twice,
        c(
          once,
          once
        )
      )
    ),
    c(
      FALSE,
      TRUE
    )
  )
})
