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
    "Cases below a pass rate of 80%:\nQuelles sont mes 5 sorties les plus rapides ? (60%)",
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
