test_that("assert_pass_rate() returns the results when each case passes often enough", {
  results <- data.frame(
    question = rep(
      c(
        "Quelles sont mes 5 sorties les plus rapides ?",
        "Liste mes compétitions de 2025."
      ),
      each = 5
    ),
    passed = c(
      TRUE,
      TRUE,
      TRUE,
      TRUE,
      FALSE,
      TRUE,
      TRUE,
      TRUE,
      TRUE,
      TRUE
    )
  )

  expect_identical(
    assert_pass_rate(
      results
    ),
    results
  )
})

test_that("assert_pass_rate() stops on a case below the pass rate", {
  results <- data.frame(
    question = rep(
      c(
        "Quelles sont mes 5 sorties les plus rapides ?",
        "Liste mes compétitions de 2025."
      ),
      each = 5
    ),
    passed = c(
      TRUE,
      TRUE,
      FALSE,
      TRUE,
      FALSE,
      TRUE,
      TRUE,
      TRUE,
      TRUE,
      TRUE
    )
  )

  expect_error(
    assert_pass_rate(
      results
    ),
    "Cases below a pass rate of 80%:\nQuelles sont mes 5 sorties les plus rapides ? (3/5 runs)",
    fixed = TRUE
  )
})

test_that("assert_pass_rate() stops on a min that is not between 0 and 1", {
  results <- data.frame(
    question = "Liste mes compétitions de 2025.",
    passed = TRUE
  )

  for (min in list(80, -0.1, "0.8", c(0.5, 0.8))) {
    expect_error(
      assert_pass_rate(
        results,
        min
      ),
      "`min` is a pass rate, between 0 and 1.",
      fixed = TRUE
    )
  }
})

test_that("assert_pass_rate() stops when there is no result to check", {
  for (results in list(
    NULL,
    data.frame(question = character(), passed = logical())
  )) {
    expect_error(
      assert_pass_rate(
        results
      ),
      "`results` has no run to check.",
      fixed = TRUE
    )
  }
})

test_that("assert_pass_rate() gives a rate to each case, even under the same question", {
  results <- data.frame(
    case = rep(
      1:2,
      each = 2
    ),
    question = "Runs?",
    passed = c(
      TRUE,
      TRUE,
      FALSE,
      TRUE
    )
  )

  expect_error(
    assert_pass_rate(
      results
    ),
    "Cases below a pass rate of 80%:\nRuns? (1/2 runs)",
    fixed = TRUE
  )
})

test_that("assert_pass_rate() does not round a rate to the limit, and says which runs made extra calls", {
  results <- data.frame(
    case = 1L,
    question = "Runs?",
    passed = rep(
      c(
        TRUE,
        FALSE
      ),
      c(
        159,
        41
      )
    ),
    too_many_calls = FALSE
  )

  expect_error(
    assert_pass_rate(
      results
    ),
    "Runs? (159/200 runs)",
    fixed = TRUE
  )
  results$passed <- TRUE
  results$too_many_calls[1:3] <- TRUE
  expect_message(
    assert_pass_rate(
      results
    ),
    "Runs with more calls than the longest answer:\nRuns? (3/200 runs)",
    fixed = TRUE
  )
})
