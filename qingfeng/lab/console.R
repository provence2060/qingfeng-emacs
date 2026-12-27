# Read a UTF-8 hex frame without evaluating the transport as R source.
local({
  stream <- file("stdin", "r")
  prompt <- commandArgs(trailingOnly = TRUE)[1L]
  options(warn = 1)
  repeat {
    line <- readLines(stream, n = 1L, warn = FALSE)
    if (!length(line)) break
    tryCatch({
      i <- seq.int(1L, nchar(line), by = 2L)
      text <- rawToChar(as.raw(strtoi(substring(line, i, i + 1L), 16L)))
      Encoding(text) <- "UTF-8"
      result <- withVisible(eval(parse(text = text), envir = .GlobalEnv))
      if (result$visible) print(result$value)
    }, error = function(e) cat("Error: ", conditionMessage(e), "\n", sep = ""))
    cat(prompt)
    flush(stdout())
  }
  close(stream)
})
