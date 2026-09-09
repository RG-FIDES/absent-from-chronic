rm(list = ls(all.names = TRUE)) # Clear the memory of variables from previous run.
cat("\014") # Clear the console
cat("Working directory: ", getwd()) # Must be set to Project Directory

# Renders slides.qmd to revealjs, then exports the deck to a PDF stack
# (one page per slide) sized for landscape A4 with decktape.
#
# Why decktape and not Chrome's `--print-to-pdf`: reveal's `?print-pdf` mode
# re-lays-out the deck under print media, where `vh` units and flex-centred
# figure blocks collapse. That silently blanked the body of every tall-figure
# slide. Decktape captures each slide in normal screen media, so the PDF
# matches what the browser shows.
#
# Requirements: Quarto CLI, Node.js (npx), and Google Chrome.
#
# Usage (from project root):
#   Rscript analysis/talks/ai4-ds-teams/render-talk-pdf.R
#   Rscript analysis/talks/ai4-ds-teams/render-talk-pdf.R --no-render
#   source("analysis/talks/ai4-ds-teams/render-talk-pdf.R")

# ---- declare-globals ---------------------------------------------------------
cli_args <- commandArgs(trailingOnly = TRUE)
skip_render <- "--no-render" %in% cli_args

path_qmd <- "./analysis/talks/ai4-ds-teams/slides.qmd"
path_html <- "./analysis/talks/ai4-ds-teams/slides.html"
path_pdf <- "./analysis/talks/ai4-ds-teams/slides.pdf"

decktape_spec <- "decktape@3.16.1"
# A4 landscape (297 x 210 mm) at 96 dpi. Must match the `width`/`height` declared
# in slides.qmd so reveal renders at scale 1 and `vh` units survive the capture.
viewport_size <- "1122x794"
slide_pause_ms <- 600L

# ---- declare-functions -------------------------------------------------------
find_browser_binary <- function() {
  # Puppeteer drives Chrome reliably; Edge often refuses the remote-debugging pipe.
  candidates <- c(
    Sys.which("chrome"),
    "C:/Program Files/Google/Chrome/Application/chrome.exe",
    "C:/Program Files (x86)/Google/Chrome/Application/chrome.exe",
    Sys.which("chromium"),
    Sys.which("chromium-browser"),
    Sys.which("msedge"),
    "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    "C:/Program Files/Microsoft/Edge/Application/msedge.exe"
  )

  candidates <- unique(candidates[nzchar(candidates)])
  existing <- candidates[file.exists(candidates)]

  if (length(existing) == 0L) {
    stop("No Chrome/Chromium binary found. Install Google Chrome.", call. = FALSE)
  }
  existing[[1]]
}

render_deck <- function(qmd_file) {
  quarto_binary <- Sys.which("quarto")
  if (!nzchar(quarto_binary)) {
    stop("Quarto CLI not found on PATH. Install Quarto or rerun with --no-render.", call. = FALSE)
  }

  message("Rendering: ", qmd_file)
  status <- system2(quarto_binary, args = c("render", qmd_file, "--to", "revealjs"))
  if (status != 0L) {
    stop("Quarto render failed with status ", status, ".", call. = FALSE)
  }
  invisible(TRUE)
}

export_deck_pdf <- function(html_file, pdf_file, browser_binary) {
  npx_binary <- Sys.which("npx")
  if (!nzchar(npx_binary)) {
    stop("Node.js (npx) not found on PATH. Install Node.js to run decktape.", call. = FALSE)
  }

  html_abs <- normalizePath(html_file, winslash = "/", mustWork = TRUE)
  html_url <- paste0("file:///", utils::URLencode(html_abs))
  pdf_abs <- normalizePath(pdf_file, winslash = "/", mustWork = FALSE)

  if (file.exists(pdf_abs)) {
    file.remove(pdf_abs)
  }

  args <- c(
    "-y", decktape_spec, "reveal",
    shQuote(html_url),
    shQuote(pdf_abs),
    "--chrome-path", shQuote(browser_binary),
    "--size", viewport_size,
    "--pause", slide_pause_ms
  )

  # Keep decktape from downloading its own Chromium; the local browser is used instead.
  old_skip <- Sys.getenv("PUPPETEER_SKIP_DOWNLOAD", unset = NA)
  Sys.setenv(PUPPETEER_SKIP_DOWNLOAD = "true")
  on.exit(
    if (is.na(old_skip)) {
      Sys.unsetenv("PUPPETEER_SKIP_DOWNLOAD")
    } else {
      Sys.setenv(PUPPETEER_SKIP_DOWNLOAD = old_skip)
    },
    add = TRUE
  )

  message("Exporting to PDF: ", pdf_file)
  status <- system2(npx_binary, args = args)
  if (status != 0L || !file.exists(pdf_abs)) {
    stop("decktape export failed (status ", status, ").", call. = FALSE)
  }
  invisible(TRUE)
}

# ---- render-deck -------------------------------------------------------------
if (!file.exists(path_qmd)) {
  stop("Slide source not found: ", path_qmd, " (run from project root).", call. = FALSE)
}

if (skip_render) {
  message("Skipping Quarto render (--no-render).")
} else {
  render_deck(path_qmd)
}

if (!file.exists(path_html)) {
  stop("Rendered deck not found: ", path_html, call. = FALSE)
}

# ---- export-pdf --------------------------------------------------------------
export_deck_pdf(path_html, path_pdf, find_browser_binary())

pdf_size_kb <- round(file.info(path_pdf)$size / 1024, 1)
message("Done. PDF stack written to ", path_pdf, " (", pdf_size_kb, " KB).")
