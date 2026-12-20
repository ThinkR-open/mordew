start_workers <- function(
  workers,
  package
) {
  share_libpaths()
  script <- is_script(
    package
  )
  load <- if (!script) {
    package_load(
      package
    )
  }
  mirai::daemons(
    url = mirai::local_url(),
    dispatcher = TRUE
  )
  launch_workers(
    workers
  )
  invisible(
    if (script) {
      mirai::everywhere(
        served(
          package
        ),
        served = served,
        package = package
      )[]
    } else {
      mirai::everywhere(
        load
      )[]
    }
  )
}

launch_workers <- function(
  n
) {
  commands <- mirai::launch_remote(
    n,
    remote = mirai::remote_config(
      rscript = shQuote(
        rscript()
      )
    )
  )
  for (command in commands) {
    system(
      command,
      wait = FALSE,
      ignore.stdout = TRUE
    )
  }
}

package_load <- function(
  package
) {
  path <- find.package(
    package
  )
  if (
    from_source(
      path
    )
  ) {
    return(
      bquote(
        pkgload::load_all(
          .(path),
          quiet = TRUE
        )
      )
    )
  }
  bquote(
    loadNamespace(
      .(package)
    )
  )
}

share_libpaths <- function() {
  Sys.setenv(
    R_LIBS = paste(
      .libPaths(),
      collapse = .Platform$path.sep
    )
  )
}

new_pool <- function(
  package,
  workers,
  timeout,
  queue
) {
  list2env(
    list(
      package = package,
      workers = workers,
      timeout = timeout,
      queue = queue,
      in_flight = 0,
      waiting = list()
    )
  )
}

pool_call <- function(
  pool,
  message,
  server,
  call
) {
  if (pool$in_flight < pool$workers) {
    call$open()
    return(
      run_in_pool(
        pool,
        message,
        server,
        call
      )
    )
  }
  if (
    length(
      pool$waiting
    ) >=
      pool$queue
  ) {
    return(
      failure_response(
        message,
        "The server is busy: retry later."
      )
    )
  }
  call$open()
  promises::promise(
    function(resolve, reject) {
      pool$waiting[[call$key]] <- function() {
        resolve(
          run_in_pool(
            pool,
            message,
            server,
            call
          )
        )
      }
      call$cancel <- function() {
        pool$waiting[[call$key]] <- NULL
        call$close()
        resolve(
          NULL
        )
      }
    }
  )
}

run_in_pool <- function(
  pool,
  message,
  server,
  call
) {
  pool$in_flight <- pool$in_flight + 1
  ended <- end_of(
    call
  )
  handle <- in_worker(
    message,
    pool$package,
    server,
    pool$timeout,
    call
  )
  call$cancel <- function() {
    mirai::stop_mirai(
      handle
    )
  }
  answered <- promises::then(
    handle,
    onFulfilled = function(response) {
      if (!call$cancelled) {
        response
      }
    },
    onRejected = function(error) {
      if (call$cancelled) {
        return()
      }
      replace_stopped_worker(
        handle
      )
      call$timed_out <- stopped_with(
        handle,
        timed_out
      )
      failure_response(
        message,
        worker_failure(
          handle,
          error,
          pool$timeout
        )
      )
    }
  )
  promises::finally(
    promises::then(
      answered,
      function(response) {
        after_end(
          call,
          ended,
          response
        )
      }
    ),
    onFinally = function() {
      call$close()
      if (isTRUE(call$timed_out)) {
        promises::finally(
          mirai::mirai(
            NULL
          ),
          function() {
            release_worker(
              pool
            )
          }
        )
      } else {
        release_worker(
          pool
        )
      }
    }
  )
}

end_of <- function(
  call
) {
  promises::promise(
    function(resolve, reject) {
      call$end <- function() {
        resolve(
          NULL
        )
      }
    }
  )
}

after_end <- function(
  call,
  ended,
  response
) {
  if (call$cancelled) {
    return(
      response
    )
  }
  later::later(
    call$end,
    1
  )
  promises::then(
    ended,
    function(value) {
      response
    }
  )
}

pool_task <- function(
  pool,
  message,
  server,
  call
) {
  pool$in_flight <- pool$in_flight + 1
  call$open()
  ended <- end_of(
    call
  )
  handle <- in_worker(
    message,
    pool$package,
    server,
    NULL,
    call
  )
  call$running <- promises::finally(
    promises::then(
      handle,
      onFulfilled = function(value) {
        after_end(
          call,
          ended,
          value
        )
      },
      onRejected = function(error) {
        replace_stopped_worker(
          handle
        )
      }
    ),
    function() {
      call$running <- NULL
      call$close()
      release_worker(
        pool
      )
    }
  )
  handle
}

release_worker <- function(
  pool
) {
  pool$in_flight <- pool$in_flight - 1
  if (
    length(
      pool$waiting
    ) >
      0
  ) {
    next_call <- pool$waiting[[1]]
    pool$waiting <- pool$waiting[-1]
    next_call()
  }
}

timed_out <- 5L

connection_reset <- 19L

replace_stopped_worker <- function(
  handle
) {
  if (
    stopped_with(
      handle,
      connection_reset
    )
  ) {
    launch_workers(
      1
    )
  }
}

stopped_with <- function(
  handle,
  code
) {
  is.integer(handle$data) && handle$data == code
}

worker_failure <- function(
  handle,
  error,
  timeout
) {
  if (
    stopped_with(
      handle,
      timed_out
    )
  ) {
    return(
      paste0(
        "The tool did not finish within ",
        timeout,
        " seconds."
      )
    )
  }
  paste0(
    "The worker running the tool stopped: ",
    conditionMessage(
      error
    )
  )
}

in_worker <- function(
  message,
  package,
  server,
  timeout,
  call = NULL
) {
  libs <- .libPaths()
  channel <- call$channel
  elicited <- call$elicited
  inputs <- list(
    answers = call$answers,
    client = call$client
  )
  mirai::mirai(
    worker_respond(
      message,
      package,
      server,
      libs,
      channel,
      elicited,
      inputs
    ),
    worker_respond = worker_respond,
    message = message,
    package = package,
    server = server,
    libs = libs,
    channel = channel,
    elicited = elicited,
    inputs = inputs,
    .timeout = if (!is.null(timeout) && is.finite(timeout)) timeout * 1000
  )
}

worker_respond <- function(
  message,
  package,
  server,
  libs,
  channel = NULL,
  elicited = NULL,
  inputs = NULL
) {
  .libPaths(
    libs
  )
  the$inputs <- inputs
  the$trace <- request_trace(
    message
  )
  the$call <- if (!is.null(channel)) {
    new_context(
      channel,
      server$name
    )
  }
  on.exit({
    send_end(
      the$call
    )
    the$call <- the$inputs <- the$trace <- NULL
  })
  stdout_to_stderr(
    handle_message(
      message,
      server,
      served(
        package
      ),
      elicited
    )
  )
}

stdout_to_stderr <- function(
  code
) {
  sink(
    stderr()
  )
  on.exit(
    sink()
  )
  code
}

is_worker_call <- function(
  message
) {
  message[["method"]] %in%
    c(
      "tools/call",
      "resources/read",
      "prompts/get",
      "completion/complete"
    )
}
