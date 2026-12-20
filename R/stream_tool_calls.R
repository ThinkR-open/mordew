stream_tool_calls <- function(
  lines,
  package
) {
  blocks <- unlist(
    lapply(
      parse_stream(
        lines
      ),
      function(message) {
        message[["message"]][["content"]]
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
        )
      },
      blocks
    ),
    function(block) {
      list(
        tool = sub(
          tool_prefix(
            package
          ),
          "",
          block$name,
          fixed = TRUE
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
