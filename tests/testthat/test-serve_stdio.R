serve_lines <- function(
  lines,
  front = new_front()
) {
  written <- character()
  serve_stdio(
    lines_input(
      lines
    ),
    function(line) {
      written <<- c(
        written,
        line
      )
    },
    front
  )
  written
}

test_that("serve_stdio() answers each request on its own line", {
  expect_equal(
    serve_lines(
      c(
        '{"jsonrpc":"2.0","id":1,"method":"ping"}',
        '{"jsonrpc":"2.0","id":2,"method":"ping"}'
      )
    ),
    c(
      '{"jsonrpc":"2.0","id":1,"result":{}}',
      '{"jsonrpc":"2.0","id":2,"result":{}}'
    )
  )
})

test_that("serve_stdio() writes nothing for a notification", {
  expect_equal(
    serve_lines(
      c(
        '{"jsonrpc":"2.0","method":"notifications/initialized"}',
        '{"jsonrpc":"2.0","id":1,"method":"ping"}'
      )
    ),
    '{"jsonrpc":"2.0","id":1,"result":{}}'
  )
})

test_that("serve_stdio() answers a line that is not JSON with a parse error", {
  expect_equal(
    serve_lines(
      c(
        "not json",
        '{"jsonrpc":"2.0","id":1,"method":"ping"}'
      )
    ),
    c(
      '{"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"Parse error"}}',
      '{"jsonrpc":"2.0","id":1,"result":{}}'
    )
  )
})

test_that("serve_stdio() skips a line that is empty", {
  expect_equal(
    serve_lines(
      c(
        "",
        "  ",
        '{"jsonrpc":"2.0","id":1,"method":"ping"}'
      )
    ),
    '{"jsonrpc":"2.0","id":1,"result":{}}'
  )
})

test_that("serve_stdio() answers a line that is the path of a file with a parse error", {
  request <- withr::local_tempfile()
  writeLines(
    '{"jsonrpc":"2.0","id":7,"method":"ping"}',
    request
  )

  expect_equal(
    serve_lines(
      request
    ),
    '{"jsonrpc":"2.0","id":null,"error":{"code":-32700,"message":"Parse error"}}'
  )
})

test_that("serve_stdio() writes numbers without rounding them", {
  expect_match(
    serve_lines(
      '{"jsonrpc":"2.0","id":1,"method":"tools/list"}',
      new_front(
        registry = list(
          share_runs = list(
            fun = "share_runs",
            tool = list(
              name = "share_runs",
              description = "Share of runs above a pace.",
              inputSchema = type_object(
                share = type_number(
                  min = 0.123456
                )
              )$schema
            ),
            returns = "text"
          )
        )
      )
    ),
    '"minimum":0.123456',
    fixed = TRUE
  )
})

test_that("serve_stdio() answers a JSON null as an invalid request", {
  expect_equal(
    serve_lines(
      "null"
    ),
    '{"jsonrpc":"2.0","id":null,"error":{"code":-32600,"message":"Invalid Request"}}'
  )
})

test_that("serve_stdio() keeps UTF-8 text intact in a C locale", {
  echo <- function(
    text
  ) {
    text
  }
  line <- rawToChar(
    charToRaw(
      paste0(
        '{"jsonrpc":"2.0","id":1,"method":"tools/call",',
        '"params":{"name":"echo","arguments":{"text":"Café ☕"}}}'
      )
    )
  )
  withr::local_locale(
    c(
      LC_CTYPE = "C"
    )
  )

  expect_equal(
    serve_lines(
      line,
      in_process_front(
        registry = list(
          echo = list(
            fun = "echo",
            tool = list(
              name = "echo",
              description = "Send the text back.",
              inputSchema = type_object(
                text = type_string()
              )$schema
            ),
            returns = "text"
          )
        ),
        envir = environment()
      )
    ),
    paste0(
      '{"jsonrpc":"2.0","id":1,"result":{"content":',
      '[{"type":"text","text":"Café ☕"}]}}'
    )
  )
})

test_that("serve_stdio() sends what a tool prints to stderr", {
  chatty <- function() {
    print(
      "debug"
    )
    "done"
  }
  written <- NULL

  expect_equal(
    capture.output(
      written <- serve_lines(
        '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"chatty"}}',
        in_process_front(
          registry = list(
            chatty = list(
              fun = "chatty",
              tool = list(
                name = "chatty",
                description = "Print, then answer.",
                inputSchema = type_object()$schema
              ),
              returns = "text"
            )
          ),
          envir = environment()
        )
      ),
      type = "message"
    ),
    '[1] "debug"'
  )
  expect_equal(
    written,
    '{"jsonrpc":"2.0","id":1,"result":{"content":[{"type":"text","text":"done"}]}}'
  )
})

test_that("serve_stdio() passes the resources and prompts of the front", {
  expect_equal(
    serve_lines(
      c(
        '{"jsonrpc":"2.0","id":1,"method":"resources/list"}',
        '{"jsonrpc":"2.0","id":2,"method":"prompts/list"}'
      ),
      new_front(
        resources = list(
          "runlog://surfaces" = list(
            fun = "surfaces",
            resource = list(
              uri = "runlog://surfaces",
              name = "surfaces"
            )
          )
        ),
        prompts = list(
          review_run = list(
            fun = "review_run",
            prompt = list(
              name = "review_run"
            )
          )
        )
      )
    ),
    c(
      '{"jsonrpc":"2.0","id":1,"result":{"resources":[{"uri":"runlog://surfaces","name":"surfaces"}]}}',
      '{"jsonrpc":"2.0","id":2,"result":{"prompts":[{"name":"review_run"}]}}'
    )
  )
})

test_that("serve_stdio() answers the completion requests beyond its rate limit with an error", {
  expect_equal(
    serve_lines(
      '{"jsonrpc":"2.0","id":1,"method":"completion/complete"}',
      new_front(
        limits = rate_limits(
          0,
          0,
          20
        )
      )
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32603,"message":"Too many completion requests: retry later."}}'
  )
})

test_that("serve_stdio() passes the task store of the front", {
  expect_equal(
    serve_lines(
      '{"jsonrpc":"2.0","id":1,"method":"tasks/get","params":{"taskId":"nope"}}',
      new_front(
        tasks = new_task_store(
          start = function(message, call) {
            list(
              data = NULL
            )
          },
          wait = wait_promise
        )
      )
    ),
    '{"jsonrpc":"2.0","id":1,"error":{"code":-32602,"message":"Failed to retrieve task: Task not found"}}'
  )
})

test_that("serve_stdio() writes an answer that comes later, before it stops", {
  local_mocked_bindings(
    front_respond = function(
      text,
      front,
      peer
    ) {
      promises::promise(
        function(resolve, reject) {
          later::later(
            function() {
              resolve(
                rpc_response(
                  1,
                  list(
                    result = empty_object()
                  )
                )
              )
            },
            0.3
          )
        }
      )
    }
  )

  expect_equal(
    serve_lines(
      '{"jsonrpc":"2.0","id":1,"method":"tools/call"}'
    ),
    '{"jsonrpc":"2.0","id":1,"result":{}}'
  )
})

test_that("serve_stdio() stops the calls that wait for an answer of the client when its input closes", {
  front <- new_front()
  call <- list2env(
    list(
      id = 1,
      cancelled = FALSE
    )
  )
  local_mocked_bindings(
    front_respond = function(
      text,
      front,
      peer
    ) {
      promises::promise(
        function(resolve, reject) {
          call$cancel <- function() {
            resolve(
              NULL
            )
          }
          front$elicitations[["mordew-1"]] <- list(
            call = call
          )
          later::later(
            function() {
              resolve(
                NULL
              )
            },
            5
          )
        }
      )
    }
  )

  expect_message(
    serve_lines(
      '{"jsonrpc":"2.0","id":1,"method":"tools/call"}',
      front
    ),
    "Request 1 cancelled: the client closed its stream",
    fixed = TRUE
  )
  expect_true(
    call$cancelled
  )
})

test_that("serve_stdio() reads the next request after one it fails to handle", {
  local_mocked_bindings(
    front_respond = function(
      text,
      front,
      peer
    ) {
      if (text == "boom") {
        stop(
          "Boom."
        )
      }
      rpc_response(
        1,
        list(
          result = empty_object()
        )
      )
    }
  )

  expect_message(
    written <- serve_lines(
      c(
        "boom",
        '{"jsonrpc":"2.0","id":1,"method":"ping"}'
      )
    ),
    "Boom."
  )
  expect_equal(
    written,
    '{"jsonrpc":"2.0","id":1,"result":{}}'
  )
})

test_that("stdin_input() reads the lines of a socket, until it has no pipe left", {
  url <- "inproc://mordew-stdin"
  pull <- nanonext::socket(
    "pull",
    listen = url
  )
  withr::defer(
    close(
      pull
    )
  )
  push <- nanonext::socket(
    "push",
    dial = url
  )
  input <- stdin_input(
    pull
  )
  line <- input()
  nanonext::send(
    push,
    "ping\r\n",
    mode = "raw",
    block = 500
  )

  expect_identical(
    wait_for(
      line
    ),
    "ping"
  )
  close(
    push
  )
  expect_true(
    wait_for(
      promises::then(
        input(),
        function(line) {
          is.null(
            line
          )
        }
      )
    )
  )
})

test_that("stdin_input() reads every line of a socket, when they come three at a time", {
  url <- "inproc://mordew-stdin-bursts"
  pull <- nanonext::socket(
    "pull",
    listen = url
  )
  withr::defer(
    close(
      pull
    )
  )
  push <- nanonext::socket(
    "push",
    dial = url
  )
  withr::defer(
    close(
      push
    )
  )
  input <- stdin_input(
    pull
  )
  read <- 0
  read_next <- function() {
    promises::then(
      input(),
      function(line) {
        read <<- read + 1
        if (read < 3000) {
          read_next()
        }
      }
    )
  }
  read_next()
  for (burst in 1:1000) {
    for (line in 1:3) {
      nanonext::send(
        push,
        "ping\n",
        mode = "raw",
        block = 500
      )
    }
    deadline <- Sys.time() + 2
    while (read < burst * 3 && Sys.time() < deadline) {
      later::run_now(
        0.001
      )
    }
    if (read < burst * 3) {
      break
    }
  }

  expect_identical(
    read,
    3000
  )
})

test_that("serve_stdio() lets the front write to the client while it handles a request", {
  local_mocked_bindings(
    front_respond = function(
      text,
      front,
      peer
    ) {
      peer$send(
        list(
          jsonrpc = "2.0",
          method = "notifications/progress"
        )
      )
      rpc_response(
        1,
        list(
          result = empty_object()
        )
      )
    }
  )

  expect_equal(
    serve_lines(
      '{"jsonrpc":"2.0","id":1,"method":"tools/call"}'
    ),
    c(
      '{"jsonrpc":"2.0","method":"notifications/progress"}',
      '{"jsonrpc":"2.0","id":1,"result":{}}'
    )
  )
})
