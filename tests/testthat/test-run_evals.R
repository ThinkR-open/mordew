test_that("run_evals() reports each case with the calls of the model", {
  skip_on_os(
    "windows"
  )
  local_fake_claude(
    withr::local_tempdir()
  )

  expect_identical(
    as.data.frame(
      run_evals(
        list(
          eval_case(
            "Mes 3 séances de fractionné les plus rapides.",
            tool_call(
              "fastest_runs",
              n = 3,
              type = "interval"
            )
          )
        ),
        mordew_wd = local_runlog()
      )
    ),
    data.frame(
      case = 1L,
      question = "Mes 3 séances de fractionné les plus rapides.",
      run = 1L,
      passed = TRUE,
      expected = 'fastest_runs {"n":3,"type":"interval"}',
      calls = 'fastest_runs {"n":3,"type":"interval"}',
      n_calls = 1L,
      too_many_calls = FALSE
    )
  )
})

test_that("run_evals() reports a case the model fails", {
  skip_on_os(
    "windows"
  )
  local_fake_claude(
    withr::local_tempdir()
  )

  expect_false(
    run_evals(
      list(
        eval_case(
          "Quelles sont mes 3 plus longues distances en compétition ?",
          tool_call(
            "longest_runs",
            n = 3,
            type = "race"
          )
        )
      ),
      mordew_wd = local_runlog()
    )$passed
  )
})

test_that("run_evals() asks each case several times", {
  skip_on_os(
    "windows"
  )
  local_fake_claude(
    withr::local_tempdir()
  )

  results <- run_evals(
    list(
      eval_case(
        "Mes 3 séances de fractionné les plus rapides.",
        tool_call(
          "fastest_runs",
          n = 3,
          type = "interval"
        )
      ),
      eval_case(
        "Quel temps fera-t-il demain à Bruxelles ?"
      )
    ),
    runs = 2,
    mordew_wd = local_runlog()
  )

  expect_identical(
    results$question,
    rep(
      c(
        "Mes 3 séances de fractionné les plus rapides.",
        "Quel temps fera-t-il demain à Bruxelles ?"
      ),
      each = 2
    )
  )
  expect_identical(
    results$run,
    c(
      1L,
      2L,
      1L,
      2L
    )
  )
})

test_that("run_evals() flags more calls than the longest answer", {
  skip_on_os(
    "windows"
  )
  local_fake_claude(
    withr::local_tempdir()
  )

  expect_true(
    run_evals(
      list(
        eval_case(
          "Quel temps fera-t-il demain à Bruxelles ?"
        )
      ),
      mordew_wd = local_runlog()
    )$too_many_calls
  )
})

test_that("run_evals() asks the questions through another client", {
  results <- run_evals(
    list(
      eval_case(
        "Show me my long runs in 2024.",
        tool_call(
          "get_runs",
          year = 2024
        )
      )
    ),
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      list(
        list(
          tool = "get_runs",
          args = list(
            year = 2024
          )
        ),
        list(
          tool = "asked",
          args = list(
            question = question,
            mordew_wd = mordew_wd
          )
        )
      )
    }
  )

  expect_true(
    results$passed
  )
  expect_identical(
    results$calls,
    paste(
      'get_runs {"year":2024} + asked',
      '{"question":"Show me my long runs in 2024.","mordew_wd":"runlog"}'
    )
  )
})

test_that("run_evals() takes a list of cases only", {
  expect_error(
    run_evals(
      eval_case(
        "Longest runs?"
      )
    ),
    "`cases` is a list of `eval_case()`.",
    fixed = TRUE
  )
})

test_that("run_evals() keeps the runs so far when the client fails, and records the error as a failed run", {
  answers <- list(
    list(),
    "API Error: 529",
    list()
  )
  results <- run_evals(
    list(
      eval_case(
        "Hello!"
      )
    ),
    runs = 3,
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      answer <- answers[[1]]
      answers <<- answers[-1]
      if (is.character(answer)) {
        stop(
          answer
        )
      }
      answer
    }
  )

  expect_identical(
    as.data.frame(
      results
    )[c(
      "run",
      "passed",
      "calls"
    )],
    data.frame(
      run = 1:3,
      passed = c(
        TRUE,
        FALSE,
        TRUE
      ),
      calls = c(
        "",
        "error: API Error: 529",
        ""
      )
    )
  )
})

test_that("run_evals() keeps two cases with the same question apart", {
  calls <- list(
    list(),
    list(
      tool_call(
        "get_runs"
      )
    )
  )
  results <- run_evals(
    list(
      eval_case(
        "Runs?"
      ),
      eval_case(
        "Runs?",
        tool_call(
          "get_runs"
        )
      )
    ),
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      run <- calls[[1]]
      calls <<- calls[-1]
      run
    }
  )

  expect_identical(
    results$case,
    1:2
  )
  expect_identical(
    capture.output(
      print(
        results
      )
    ),
    c(
      "   runs  result    tools the model called",
      "",
      "Runs?",
      "    1/1  passed    no tool called",
      "",
      "Runs?",
      "    1/1  passed    get_runs {}",
      "",
      "2/2 runs passed"
    )
  )
})

test_that("the results of run_evals() print by question, failures last", {
  longest <- list(
    tool = "longest_runs",
    args = list(
      n = 5
    )
  )
  fastest <- list(
    tool = "fastest_runs",
    args = list(
      n = 5
    )
  )
  # The calls of the model, run after run
  calls <- list(
    list(
      fastest
    ),
    list(
      longest
    ),
    list(
      longest
    ),
    list(
      fastest
    ),
    list(
      fastest
    ),
    list(
      fastest
    )
  )
  results <- run_evals(
    list(
      eval_case(
        "Longest runs?",
        tool_call(
          "longest_runs",
          n = 5
        )
      ),
      eval_case(
        "Fastest runs?",
        tool_call(
          "fastest_runs",
          n = 5
        )
      )
    ),
    runs = 3,
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      run <- calls[[1]]
      calls <<- calls[-1]
      run
    }
  )

  expect_identical(
    capture.output(
      print(
        results
      )
    ),
    c(
      "   runs  result    tools the model called",
      "",
      "Fastest runs?",
      '    3/3  passed    fastest_runs {"n":5}',
      "",
      "Longest runs?",
      '    2/3  passed    longest_runs {"n":5}',
      '    1/3  failed    fastest_runs {"n":5}',
      '         expected  longest_runs {"n":5}',
      "",
      "5/6 runs passed"
    )
  )
})

test_that("the results of run_evals() print extra calls and no call", {
  results <- run_evals(
    list(
      eval_case(
        "Fastest runs?",
        tool_call(
          "fastest_runs",
          n = 5
        )
      ),
      eval_case(
        "Longest runs?",
        tool_call(
          "longest_runs",
          n = 5
        )
      ),
      eval_case(
        "Weather tomorrow?"
      )
    ),
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      if (question == "Longest runs?") {
        list(
          list(
            tool = "longest_runs",
            args = list(
              n = 5
            )
          ),
          list(
            tool = "search_notes",
            args = list(
              text = "10 km + 5 km"
            )
          )
        )
      }
    }
  )

  expect_identical(
    capture.output(
      print(
        results
      )
    ),
    c(
      "   runs  result                     tools the model called",
      "",
      "Weather tomorrow?",
      "    1/1  passed                     no tool called",
      "",
      "Longest runs?",
      '    1/1  passed with extra call(s)  longest_runs {"n":5}',
      '                                    search_notes {"text":"10 km + 5 km"}',
      "",
      "Fastest runs?",
      "    1/1  failed                     no tool called",
      '         expected                   fastest_runs {"n":5}',
      "",
      "2/3 runs passed, 1 with extra call(s)"
    )
  )
})

test_that("some columns of the results of run_evals() print as a table", {
  results <- run_evals(
    list(
      eval_case(
        "Weather tomorrow?"
      )
    ),
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      list()
    }
  )

  expect_identical(
    capture.output(
      print(
        results[c(
          "question",
          "calls"
        )]
      )
    ),
    capture.output(
      print(
        as.data.frame(
          results
        )[c(
          "question",
          "calls"
        )]
      )
    )
  )
})

test_that("run_evals() describes the answers expected", {
  results <- run_evals(
    list(
      eval_case(
        "Weather in Brussels?",
        tool_call(
          "weather",
          city = partial(
            "Brussels, Belgium"
          )
        ),
        list(
          tool_call(
            "cities"
          ),
          tool_call(
            "weather",
            city = "Brussels"
          )
        )
      )
    ),
    mordew_wd = "runlog",
    client = function(question, mordew_wd) {
      list()
    }
  )

  expect_identical(
    results$expected,
    paste(
      'weather {"city":partial("Brussels, Belgium")}',
      'or cities {} + weather {"city":"Brussels"}'
    )
  )
})
