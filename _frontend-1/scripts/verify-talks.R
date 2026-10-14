# Purpose: Snapshot and audit the bounded 2026-10-14 three-talk publishing update.
# Not a render hook: called by audit-fidelity.R; never writes EDITED prose.
rm(list = ls(all.names = TRUE))
cat("\014")
cat("Working directory: ", getwd())

# ---- declare-functions -------------------------------------------------------
talk_refresh_snapshot <- function(frontend_path) {
  for (package in c("digest", "jsonlite", "yaml")) {
    if (!requireNamespace(package, quietly = TRUE)) stop("Required package: ", package)
  }
  frontend <- normalizePath(frontend_path, winslash = "/", mustWork = TRUE)
  root <- dirname(frontend)
  output <- file.path(frontend, "scripts", "talk-refresh-baseline.json")
  if (file.exists(output)) stop("Snapshot already exists; do not reset the approved baseline.")
  edited <- list.files(file.path(frontend, "content"), "\\.(qmd|md)$",
                       recursive = TRUE, full.names = TRUE)
  sources <- list.files(file.path(root, "analysis/talks"), "\\.(qmd|R)$",
                        recursive = TRUE, full.names = TRUE)
  paths <- c(edited, sources, file.path(root, ".gitignore"),
             file.path(frontend, c("publishing-contract.prompt.md", "README.md")))
  hashes <- setNames(lapply(paths, function(path) {
    toupper(digest::digest(file = path, algo = "sha256"))
  }), substring(paths, nchar(root) + 2L))
  config <- yaml::read_yaml(file.path(frontend, "_quarto.yml"))
  jsonlite::write_json(list(
    operation = "2026-10-14-three-talks",
    hashes = hashes,
    render = config$project$render,
    navbar = config$website$navbar
  ), output, auto_unbox = TRUE, pretty = TRUE)
  message("Immutable pre-write snapshot: ", output)
}

verify_talk_refresh <- function(frontend_path) {
  for (package in c("digest", "jsonlite", "yaml", "xml2")) {
    if (!requireNamespace(package, quietly = TRUE)) stop("Required package: ", package)
  }
  frontend <- normalizePath(frontend_path, winslash = "/", mustWork = TRUE)
  root <- dirname(frontend)
  site <- file.path(frontend, "_site")
  slugs <- c("minding-the-agents", "project-overview", "ai4-ds-teams")
  titles <- c("Minding the Agents", "Project Overview", "AI for Data Science Teams")
  expected_baseline <- "2FE4FD395D6911BC8E2BD128A70E404E4967DB3C75E39D22D13B4EAA6C20F559"
  checks <- list()
  notes <- character()
  add <- function(ok, message, remediation = "Reconcile this update and rerun the audit.") {
    checks[[length(checks) + 1L]] <<- list(
      status = if (isTRUE(ok)) "pass" else "fail",
      message = paste0(message, if (isTRUE(ok)) "" else paste0(" Remediation: ", remediation))
    )
  }
  sha <- function(path) {
    if (!file.exists(path)) return(NA_character_)
    toupper(digest::digest(file = path, algo = "sha256"))
  }
  baseline <- jsonlite::read_json(file.path(frontend, "scripts/talk-refresh-baseline.json"),
                                  simplifyVector = TRUE)
  map_key <- "_frontend-1/content/site-map.qmd"
  add(identical(baseline$hashes[[map_key]], expected_baseline),
      "Site Map pre-write snapshot matches the approved edited_sha256.")
  map_path <- file.path(frontend, "content/site-map.qmd")
  text <- rawToChar(readBin(map_path, "raw", n = file.info(map_path)$size))
  old_branch <- paste0(
    "    \u2514\u2500\u2500 Minding the Agents                   REDIRECT  \u2192 analysis/talks/minding-the-agents/slides.html\n",
    "        (talk slides)")
  new_branch <- paste0(
    "    \u251c\u2500\u2500 Minding the Agents                   REDIRECT  \u2192 analysis/talks/minding-the-agents/slides.html\n",
    "    \u2502   (talk slides)\n",
    "    \u251c\u2500\u2500 Project Overview                     REDIRECT  \u2192 analysis/talks/project-overview/slides.html\n",
    "    \u2502   (project-overview)\n",
    "    \u2514\u2500\u2500 AI for Data Science Teams            REDIRECT  \u2192 analysis/talks/ai4-ds-teams/slides.html\n",
    "        (ai4-ds-teams)")
  addition <- paste0(
    "\n## Talks\n\nPresentations:\n\n",
    "- [Minding the Agents](docs/minding-the-agents.html)\n",
    "- [Project Overview](docs/project-overview.html)\n",
    "- [AI for Data Science Teams](docs/ai4-ds-teams.html)\n")
  if (grepl("\r\n", text, fixed = TRUE)) {
    old_branch <- gsub("\n", "\r\n", old_branch, fixed = TRUE)
    new_branch <- gsub("\n", "\r\n", new_branch, fixed = TRUE)
    addition <- gsub("\n", "\r\n", addition, fixed = TRUE)
  }
  reversed <- sub(new_branch, old_branch, text, fixed = TRUE)
  reversed <- sub(addition, "", reversed, fixed = TRUE)
  reversed_hash <- toupper(digest::digest(charToRaw(reversed), algo = "sha256",
                                         serialize = FALSE))
  add(grepl(new_branch, text, fixed = TRUE) && endsWith(text, addition) &&
        identical(reversed_hash, expected_baseline),
      "Bounded Site Map delta only: reversing Docs additions and Talks appendix restores exact baseline bytes.")
  unchanged <- setdiff(names(baseline$hashes),
                       c(map_key, "_frontend-1/publishing-contract.prompt.md"))
  drift <- unchanged[!vapply(unchanged, function(path) {
    identical(sha(file.path(root, path)), baseline$hashes[[path]])
  }, logical(1))]
  add(length(drift) == 0L,
      paste0("Preservation snapshot: ", length(unchanged), " files checked; drift: ",
             if (length(drift)) paste(drift, collapse = ", ") else "none",
             " (other EDITED prose, talk QMD/R sources, human .gitignore and README)."))
  for (slug in slugs[-1L]) {
    path <- paste0("_frontend-1/content/docs/", slug, ".qmd")
    add(!path %in% names(baseline$hashes) && file.exists(file.path(root, path)),
        paste0(path, ": INITIALIZE applied only to an absent page; resulting SHA256 ",
               sha(file.path(root, path)), ". Creation consumed; preserve on later runs."))
  }
  notes <- c(notes,
    "## Site Map Revision Ledger",
    "",
    "- Operation: `2026-10-14-three-talks`, REVISE_IN_PLACE, **consumed**; never replay.",
    paste0("- Matched pre-write edited_sha256: `", expected_baseline, "`."),
    paste0("- Resulting edited SHA256: `", sha(map_path), "`."),
    "- All prose outside the exact Docs branch delta and appended Talks section is byte-identical.",
    "- Grounding: contracted navigation and the three `analysis/talks/<slug>/slides.qmd` presentations; no new statistical coverage claims.",
    "- Contract owner consumed the operation and set Site Map mode to PRESERVE; the baseline remains historical evidence.",
    "")

  config <- yaml::read_yaml(file.path(frontend, "_quarto.yml"))
  add(all(baseline$render %in% config$project$render) &&
        length(config$project$render) == length(baseline$render) + 2L &&
        !any(grepl("[*?]", config$project$render)),
      paste0("Explicit render list retains all ", length(baseline$render),
             " prior entries and adds only two talk stubs."))
  prior_navbar <- jsonlite::read_json(
    file.path(frontend, "scripts/talk-refresh-baseline.json"))$navbar
  current_navbar <- config$website$navbar
  current_navbar$left[[length(current_navbar$left)]]$menu <-
    head(current_navbar$left[[length(current_navbar$left)]]$menu, -2L)
  add(identical(current_navbar, prior_navbar),
      "All prior navbar entries, labels, hierarchy, and right-side links are preserved.")
  printed <- sub("\\.qmd$", ".html", config$project$render)
  add(all(file.exists(file.path(site, printed))) && file.exists(file.path(site, "index.html")),
      paste0("Rendered page reconciliation: ", length(printed), " pages plus root index.html."))
  home <- xml2::read_html(file.path(site, "content/index.html"))
  docs_menu <- xml2::xml_find_first(home,
    "//a[normalize-space(.)='Docs']/following-sibling::ul")
  docs_links <- xml2::xml_find_all(docs_menu, ".//a")
  docs_names <- trimws(xml2::xml_text(docs_links))
  add(identical(docs_names, c("Site Map", "Project Proposal", titles)),
      "Actual printed Docs menu labels and ordering match all five contracted entries.")
  nav_links <- xml2::xml_attr(xml2::xml_find_all(home, "//nav//a[@href]"), "href")
  resolve <- function(base, url) {
    url <- trimws(url)
    if (!nzchar(url) || grepl("^(#|//|[A-Za-z][A-Za-z0-9+.-]*:)", url)) return(NULL)
    url <- utils::URLdecode(sub("[?#].*$", "", url))
    if (!nzchar(url)) return(NULL)
    target <- if (startsWith(url, "/")) file.path(site, substring(url, 2L)) else file.path(dirname(base), url)
    normalizePath(target, winslash = "/", mustWork = FALSE)
  }
  nav_targets <- Filter(Negate(is.null), lapply(nav_links, function(url) {
    resolve(file.path(site, "content/index.html"), url)
  }))
  add(all(file.exists(unlist(nav_targets))), "All printed navbar local links resolve.")

  # Scan HTML attributes and recursively loaded CSS, including embedded CSS.
  css_urls <- function(text) {
    tokens <- regmatches(text, gregexpr("url\\([^)]*\\)", text, perl = TRUE))[[1]]
    if (!length(tokens)) return(character())
    trimws(gsub("^[\"']|[\"']$", "", trimws(sub("\\)$", "", sub("^url\\(", "", tokens)))))
  }
  is_remote <- function(url) grepl("^(https?:)?//", trimws(url))
  for (i in seq_along(slugs)) {
    slug <- slugs[[i]]
    source <- file.path(root, "analysis/talks", slug)
    dest <- file.path(site, "content/docs", slug)
    files <- c("slides.html",
      paste0("slides_files/", list.files(file.path(source, "slides_files"), recursive = TRUE,
                                         all.files = TRUE, no.. = TRUE)),
      paste0("images/", list.files(file.path(source, "images"), recursive = TRUE,
                                   all.files = TRUE, no.. = TRUE)))
    files <- files[!grepl("\\.(md|qmd|r|pdf)$", files, ignore.case = TRUE)]
    actual <- list.files(dest, recursive = TRUE, all.files = TRUE, no.. = TRUE)
    add(setequal(files, actual) && all(vapply(files, function(path) {
      identical(sha(file.path(source, path)), sha(file.path(dest, path)))
    }, logical(1))), paste0(slug, ": ", length(files),
                           " published bundle files match source SHA256; no extra files or source notes."))
    stub <- file.path(site, "content/docs", paste0(slug, ".html"))
    stub_doc <- xml2::read_html(stub)
    refresh <- xml2::xml_attr(xml2::xml_find_first(stub_doc,
      "//meta[translate(@http-equiv,'REFSH','refsh')='refresh']"), "content")
    add(identical(refresh, paste0("0; url=", slug, "/slides.html")) &&
          file.exists(file.path(dest, "slides.html")),
        paste0(slug, ": printed meta redirect resolves to the contracted deck."))
    href <- xml2::xml_attr(docs_links[[i + 2L]], "href")
    add(identical(resolve(file.path(site, "content/index.html"), href),
                  normalizePath(stub, winslash = "/", mustWork = TRUE)),
        paste0(slug, ": actual Docs menu link resolves to its rendered stub."))
    deck <- file.path(dest, "slides.html")
    doc <- xml2::read_html(deck)
    slide_count <- length(xml2::xml_find_all(doc, "//section[contains(concat(' ',normalize-space(@class),' '),' slide ')]"))
    attrs <- c("src", "href", "poster", "data-src", "data-background-image",
               "data-background-video", "data-background-iframe")
    urls <- unlist(lapply(attrs, function(attr) {
      xml2::xml_attr(xml2::xml_find_all(doc, paste0("//*[@", attr, "]")), attr)
    }))
    urls <- c(urls, css_urls(paste(xml2::xml_text(xml2::xml_find_all(doc, "//style")),
                                 collapse = "\n")),
              css_urls(paste(xml2::xml_attr(xml2::xml_find_all(doc, "//*[@style]"), "style"),
                             collapse = "\n")))
    resources <- c(
      xml2::xml_attr(xml2::xml_find_all(doc, "//script[@src]|//img[@src]|//iframe[@src]|//audio[@src]|//video[@src]|//source[@src]"), "src"),
      xml2::xml_attr(xml2::xml_find_all(doc, "//link[@href]"), "href"),
      xml2::xml_attr(xml2::xml_find_all(doc, "//*[@data-src]"), "data-src"))
    scripts <- paste(xml2::xml_text(xml2::xml_find_all(doc, "//script[not(@src)]")), collapse = "\n")
    remote_resources <- resources[is_remote(resources)]
    add(!length(remote_resources) &&
          !grepl("mathjax:\\s*['\"]https?://|\\bRevealMath\\s*[,\\]]", scripts, perl = TRUE),
        paste0(slug, ": no external HTML runtime resources or active CDN MathJax loader; native MathML rendering."))
    queue <- unique(unlist(lapply(urls, function(url) resolve(deck, url))))
    seen <- character()
    missing <- character()
    while (length(queue)) {
      path <- queue[[1]]
      queue <- queue[-1]
      if (path %in% seen) next
      seen <- c(seen, path)
      if (!startsWith(path, paste0(normalizePath(site, winslash = "/"), "/")) ||
          !file.exists(path)) {
        missing <- c(missing, path)
        next
      }
      if (grepl("\\.css$", path, ignore.case = TRUE)) {
        css <- paste(readLines(path, warn = FALSE), collapse = "\n")
        css_refs <- css_urls(css)
        remote_resources <- c(remote_resources, css_refs[is_remote(css_refs)])
        queue <- c(queue, unlist(lapply(css_refs, function(url) resolve(path, url))))
      }
    }
    add(length(missing) == 0L && slide_count > 0L,
        paste0(slug, ": ", slide_count, " rendered slide sections; ",
               length(seen), " local HTML/CSS dependencies checked; missing/escaping: ",
               if (length(missing)) paste(missing, collapse = ", ") else "none", "."))
    add(!length(remote_resources),
        paste0(slug, ": no external resources in loaded HTML/CSS dependency chain."))
  }
  browser_path <- file.path(frontend, "scripts/talk-browser-results.json")
  if (file.exists(browser_path)) {
    browser_results <- jsonlite::read_json(browser_path)
    add(identical(vapply(browser_results, `[[`, character(1), "slug"), slugs),
        "Offline browser evidence covers all three talks in Docs order.")
    for (result in browser_results) {
      deck <- file.path(site, "content/docs", result$slug, "slides.html")
      add(identical(result$status, "PASS") &&
            identical(result$deck_sha256, sha(deck)) &&
            length(result$brokenImages) == 0L &&
            length(result$failedRequestsOrExceptions) == 0L &&
            result$remoteRequests == 0L,
          paste0(result$slug, ": SHA256-locked offline Edge test PASS; ",
                 result$slides, " slides including title, ", result$images,
                 " images loaded, ", result$mathElements,
                 " native MathML elements, no deck request failures or JS exceptions."))
    }
    if (any(vapply(browser_results, function(result) {
      length(result$preexistingStubRemoteRequests) > 0L
    }, logical(1)))) {
      checks[[length(checks) + 1L]] <- list(
        status = "warn",
        message = paste(
          "Existing Flatly website CSS requests Google Fonts (Lato) on redirect stubs.",
          "Offline redirects and all three decks work; the broader site is not fully network-independent.",
          "Remediation: separately approve localizing/disabling the site-theme webfont; no unrelated theme repair was made."
        )
      )
    }
  } else {
    add(FALSE, "Offline browser evidence missing.",
        "Run node _frontend-1/scripts/verify-talks-browser.mjs _frontend-1.")
  }
  contract <- readLines(file.path(frontend, "publishing-contract.prompt.md"),
                        warn = FALSE)
  map_start <- match("#### Site Map", contract)
  map_end <- match("#### Project Proposal", contract)
  add(!is.na(map_start) && !is.na(map_end) && map_end > map_start &&
        "- **Revision mode**: PRESERVE" %in% contract[map_start:(map_end - 1L)],
      "Site Map contract is PRESERVE; the approved revision operation is consumed.")
  list(checks = checks, notes = notes)
}
