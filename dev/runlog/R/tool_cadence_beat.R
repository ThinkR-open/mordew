#' Sound of a cadence
#'
#' Returns ten seconds of beats, one per step, to run at a cadence. Use it
#' when the user wants to hear a cadence.
#'
#' @param steps Steps per minute, from 120 to 220.
#'
#' @mcpTool cadence_beat
#' @mcpType steps type_integer(min = 120, max = 220)
#' @mcpReturns content
#' @mcpReadOnly
#' @mcpClosedWorld
#' @export
cadence_sound <- function(
  steps
) {
  rate <- 8000
  time <- seq(
    0,
    10,
    by = 1 / rate
  )
  beat <- time %% (60 / steps) < 0.03
  file <- tempfile(
    fileext = ".wav"
  )
  on.exit(
    unlink(
      file
    )
  )
  write_wav(
    beat * sin(2 * pi * 880 * time),
    rate,
    file
  )
  mordew::content_audio(
    file
  )
}

# A WAV file of one channel and 16 bits: its header, then the samples.
write_wav <- function(
  samples,
  rate,
  file
) {
  connection <- file(
    file,
    "wb"
  )
  on.exit(
    close(
      connection
    )
  )
  text <- function(x) {
    writeBin(
      charToRaw(
        x
      ),
      connection
    )
  }
  number <- function(x, size) {
    writeBin(
      as.integer(
        x
      ),
      connection,
      size = size,
      endian = "little"
    )
  }
  bytes <- 2 * length(samples)
  text("RIFF")
  number(36 + bytes, 4)
  text("WAVEfmt ")
  number(16, 4)
  number(c(1, 1), 2)
  number(c(rate, 2 * rate), 4)
  number(c(2, 16), 2)
  text("data")
  number(bytes, 4)
  number(32767 * samples, 2)
}
