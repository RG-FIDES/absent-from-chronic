# Purpose: Copy redirect target HTML files into _site/ so that meta-refresh stubs resolve
# Registered as: post-render
# Why needed: REDIRECTED pages point to standalone HTML reports that live outside
#   content/. The self-containment rule applies to content/ as a source
#   tree; the rendered _site/ needs these HTML targets placed alongside the stubs.

# Determine project root (this script runs from _frontend-1/)
project_root <- normalizePath(file.path(getwd(), ".."), winslash = "/")
site_dir <- file.path(getwd(), "_site")

# Helper: copy HTML to _site at the correct relative path
copy_html <- function(source_rel, dest_subdir, dest_filename) {
  src <- file.path(project_root, source_rel)
  dest_dir <- file.path(site_dir, "content", dest_subdir)
  if (!dir.exists(dest_dir)) dir.create(dest_dir, recursive = TRUE)
  dest <- file.path(dest_dir, dest_filename)
  if (file.exists(src)) {
    if (!file.copy(src, dest, overwrite = TRUE)) stop("HTML copy failed: ", src)
    message("Copied: ", src, " -> ", dest)
  } else {
    stop("Source not found: ", src)
  }
}

# Data Primer
copy_html(
  "analysis/data-primer-1/univariate-distributions.html",
  "data-primer",
  "univariate-distributions.html"
)

# Outcome reports
copy_html("analysis/eda-5/eda-5.html", "outcome", "eda-5.html")
copy_html("analysis/eda-71/eda-71.html", "outcome", "eda-71.html")
copy_html("analysis/eda-72/eda-72.html", "outcome", "eda-72.html")

# Predictor reports
copy_html("analysis/eda-61/eda-61.html", "predictors", "eda-61.html")
copy_html("analysis/eda-62/eda-62.html", "predictors", "eda-62.html")
copy_html("analysis/eda-63/eda-63.html", "predictors", "eda-63.html")
copy_html("analysis/eda-64/eda-64.html", "predictors", "eda-64.html")
copy_html("analysis/eda-65/eda-65.html", "predictors", "eda-65.html")

# Model reports
copy_html("analysis/model-00/model-00.html", "model", "model-00.html")
copy_html("analysis/model-0/model-0.html", "model", "model-0.html")
copy_html("analysis/model-1/model-1.html", "model", "model-1.html")
copy_html("analysis/model-2/model-2.html", "model", "model-2.html")
copy_html("analysis/model-3/model-3.html", "model", "model-3.html")

# Analysis (interpretation layer)
copy_html("analysis/eda-81/eda-81.html", "analysis", "eda-81.html")
copy_html("analysis/eda-82/eda-82.html", "analysis", "eda-82.html")

# Helper: copy a self-referencing HTML bundle (slides + libs + images) into _site
copy_bundle <- function(source_rel, dest_subdir, members) {
  src_dir <- file.path(project_root, source_rel)
  dest_dir <- file.path(site_dir, "content", dest_subdir)
  if (!dir.exists(src_dir)) {
    stop("Bundle source not found: ", src_dir)
  }
  # Validate all required members before replacing a stale deployment bundle.
  if (!all(file.exists(file.path(src_dir, members)))) {
    stop("Required bundle members missing: ", src_dir)
  }
  if (!requireNamespace("digest", quietly = TRUE)) stop("Package 'digest' is required.")
  if (dir.exists(dest_dir)) unlink(dest_dir, recursive = TRUE)
  if (dir.exists(dest_dir)) stop("Cannot clear old bundle: ", dest_dir)
  if (!dir.create(dest_dir, recursive = TRUE)) stop("Cannot create bundle: ", dest_dir)
  for (member in members) {
    member_path <- file.path(src_dir, member)
    files <- if (dir.exists(member_path)) {
      file.path(member, list.files(member_path, recursive = TRUE,
                                  all.files = TRUE, no.. = TRUE))
    } else {
      member
    }
    # Publish assets, not SOURCES.md or other authoring notes/scripts/PDFs.
    files <- files[!grepl("\\.(md|qmd|r|pdf)$", files, ignore.case = TRUE)]
    if (!length(files)) stop("Required bundle member has no publishable assets: ", member_path)
    for (relative_path in files) {
      src <- file.path(src_dir, relative_path)
      dest <- file.path(dest_dir, relative_path)
      if (!dir.exists(dirname(dest))) dir.create(dirname(dest), recursive = TRUE)
      if (!file.copy(src, dest, overwrite = TRUE)) stop("Bundle copy failed: ", src)
      if (!identical(digest::digest(file = src, algo = "sha256"),
                     digest::digest(file = dest, algo = "sha256"))) {
        stop("Bundle byte verification failed: ", dest)
      }
    }
    message("Copied and verified ", length(files), " files: ", member_path, " -> ", dest_dir)
  }
}

# Docs (talks) - revealjs deck with its own libs and images
copy_bundle(
  "analysis/talks/minding-the-agents",
  "docs/minding-the-agents",
  c("slides.html", "slides_files", "images")
)
copy_bundle(
  "analysis/talks/project-overview",
  "docs/project-overview",
  c("slides.html", "slides_files", "images")
)
copy_bundle(
  "analysis/talks/ai4-ds-teams",
  "docs/ai4-ds-teams",
  c("slides.html", "slides_files", "images")
)

message("Post-render hook complete: all redirect targets copied to _site/")
