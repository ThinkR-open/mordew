stream_tool_calls <- function(
  lines,
  package
) {
  prefix <- tool_prefix(
    package
  )
  blocks <- unlist(
    lapply(
      parse_stream(
        lines
      ),
      function(message) {
        content <- message[["message"]][["content"]]
        if (is.list(content)) content
      }
    ),
    recursive = FALSE
  )
  lapply(
    Filter(
      function(block) {
        identical(
          block$type,
          "tool_use"
        ) &&
          startsWith(
            block$name,
            prefix
          )
      },
      blocks
    ),
    function(block) {
      list(
        tool = substring(
          block$name,
          nchar(
            prefix
          ) +
            1
        ),
        args = block$input
      )
    }
  )
}

server_status <- function(
  lines,
  package
) {
  servers <- unlist(
    lapply(
      parse_stream(
        lines
      ),
      function(message) {
        message[["mcp_servers"]]
      }
    ),
    recursive = FALSE
  )
  Find(
    function(server) {
      identical(
        server$name,
        package
      )
    },
    servers
  )$status
}

stream_result <- function(
  lines,
  failed = FALSE
) {
  unlist(
    lapply(
      parse_stream(
        lines
      ),
      function(message) {
        if (
          identical(
            message$type,
            "result"
          ) &&
            (!failed || isTRUE(message$is_error))
        ) {
          message$result
        }
      }
    )
  )
}

parse_stream <- function(
  lines
) {
  Filter(
    is.list,
    lapply(
      lines,
      json_message
    )
  )
}
