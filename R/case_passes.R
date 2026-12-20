case_passes <- function(
  answers,
  calls
) {
  if (length(answers) == 0) {
    return(
      length(
        calls
      ) ==
        0
    )
  }
  any(
    vapply(
      answers,
      answer_given,
      logical(
        1
      ),
      calls = calls
    )
  )
}

answer_given <- function(
  answer,
  calls
) {
  if (length(answer) == 0) {
    return(
      length(
        calls
      ) ==
        0
    )
  }
  for (expected in answer) {
    made <- Position(
      function(call) {
        call_matches(
          expected,
          call
        )
      },
      calls
    )
    if (is.na(made)) {
      return(
        FALSE
      )
    }
    calls <- calls[-made]
  }
  TRUE
}
