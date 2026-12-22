#' Try the MCP Apps in a browser
#'
#' Serves a development client for the MCP Apps of the package: a web page
#' that does what a client such as Claude Desktop does with the page of an
#' MCP App, with no model. It lists the tools that have an `@mcpApp`; you
#' pick one and write its arguments, and it reads the page from the
#' development version of the server, shows it in a sandbox, calls the
#' tool and gives the page its result. It lets the page call the tools of
#' `@mcpVisibility app`, and shows each message exchanged. The sandbox is
#' served on the next port, `port + 1`, under the content security policy
#' that the `@mcpCsp` of the page gives. The HTML of a page that
#' [add_app()] made is read at each call: call the tool again to see a
#' change. Changing R code, such as a tool or the function of a widget,
#' means restarting `preview_apps()`.
#'
#' @param port Port of the development client, on 127.0.0.1. The sandbox
#'   takes the next one.
#' @param mordew_wd Path to the package, [get_mordew_wd()] by default.
#' @param timeout Seconds to wait for each answer of the server.
#' @param open Whether to open the development client in the browser.
#'
#' @return Nothing: called to serve the development client, until it is
#'   interrupted.
#'
#' @examples
#' \dontrun{
#' # In the folder of a package made by create_mordew(), with an MCP App:
#' preview_apps()
#' }
#' @export
preview_apps <- function(
  port = 8100,
  mordew_wd = get_mordew_wd(),
  timeout = 90,
  open = interactive()
) {
  connection <- start_server(
    package_name(
      mordew_wd
    ),
    normalizePath(
      mordew_wd
    ),
    timeout,
    apps = TRUE
  )
  on.exit(
    client_stop(
      connection
    )
  )
  client <- http_url(
    "127.0.0.1",
    port
  )
  sandbox <- nanonext::http_server(
    http_url(
      "127.0.0.1",
      port + 1
    ),
    nanonext::handler(
      "/",
      preview_sandbox(
        connection
      )
    )
  )
  sandbox$start()
  on.exit(
    sandbox$close(),
    add = TRUE
  )
  message(
    "The development client for MCP Apps is at ",
    client,
    "."
  )
  if (open) {
    later::later(
      function() {
        utils::browseURL(
          client
        )
      }
    )
  }
  nanonext::http_server(
    client,
    list(
      nanonext::handler_file(
        "/",
        preview_file(
          "client.html"
        )
      ),
      nanonext::handler(
        "/rpc",
        preview_relay(
          connection,
          client
        ),
        method = "POST"
      )
    )
  )$serve()
}

preview_file <- function(
  name
) {
  system.file(
    "preview",
    name,
    package = "mordew"
  )
}

preview_relay <- function(
  connection,
  client
) {
  function(req) {
    request <- request_of(
      req
    )
    allowed <- identical(
      request$headers[["origin"]],
      client
    )
    list(
      status = if (allowed) 200L else 403L,
      headers = c(
        "Content-Type" = "application/json"
      ),
      body = json_line(
        if (allowed) {
          relayed(
            connection,
            jsonlite::parse_json(
              request$body
            )
          )
        } else {
          relay_error(
            -32600,
            paste0(
              "Open the development client at ",
              client,
              "."
            )
          )
        }
      )
    )
  }
}

relayed <- function(
  connection,
  message
) {
  tryCatch(
    client_request(
      connection,
      message$method,
      message$params
    ),
    error = function(error) {
      relay_error(
        -32603,
        conditionMessage(
          error
        )
      )
    }
  )
}

relay_error <- function(
  code,
  message
) {
  rpc_response(
    NULL,
    rpc_error(
      code,
      message
    )
  )
}

preview_sandbox <- function(
  connection
) {
  function(req) {
    contents <- client_request(
      connection,
      "resources/read",
      list(
        uri = utils::URLdecode(
          sub(
            "^[^?]*[?]uri=",
            "",
            req$uri
          )
        )
      )
    )$result$contents
    list(
      status = 200L,
      headers = c(
        "Content-Type" = "text/html; charset=utf-8",
        "Content-Security-Policy" = sandbox_policy(
          if (length(contents) > 0) contents[[1]][["_meta"]]$ui$csp
        )
      ),
      body = read_text(
        preview_file(
          "sandbox.html"
        )
      )
    )
  }
}

sandbox_policy <- function(
  csp
) {
  resources <- unlist(
    csp$resourceDomains
  )
  sources <- list(
    "default-src" = "'none'",
    "script-src" = c(
      "'self'",
      "'unsafe-inline'",
      resources
    ),
    "style-src" = c(
      "'self'",
      "'unsafe-inline'",
      resources
    ),
    "img-src" = c(
      "'self'",
      "data:",
      resources
    ),
    "media-src" = c(
      "'self'",
      "data:",
      resources
    ),
    "font-src" = domains_or(
      resources,
      "'none'"
    ),
    "connect-src" = domains_or(
      csp$connectDomains,
      "'none'"
    ),
    "frame-src" = domains_or(
      csp$frameDomains,
      "'none'"
    ),
    "object-src" = "'none'",
    "base-uri" = domains_or(
      csp$baseUriDomains,
      "'self'"
    )
  )
  paste(
    names(
      sources
    ),
    vapply(
      sources,
      paste,
      "",
      collapse = " "
    ),
    collapse = "; "
  )
}

domains_or <- function(
  domains,
  none
) {
  if (length(domains) == 0) none else unlist(domains)
}
