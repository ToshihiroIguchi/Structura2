# Structura2 - Agent Guidelines

## Project Overview

**Structura2** is a personal tool for **Structural Equation Modeling (SEM)**, originally built with R/Shiny and being migrated to run as a **static site via ShinyLive** (WebAssembly R / WebR). It is developed and maintained by a single developer for personal use.

The application allows users to:
- Upload CSV data files with automatic encoding detection
- Define measurement and structural models via interactive table UI
- Fit SEM models using `lavaan`
- Visualize results through path diagrams (rendered via browser-side `@hpcc-js/wasm` based on `semDiagram` outputs), fit indices, and parameter tables

## Language Rules

> **All direct communication with the USER must be in Japanese.**
> **All code, comments, commit messages, documentation, and file contents must be written in English.**

This rule applies without exception.

- The official name of this application is **Structura2**. Always use **Structura2** in all titles, UI elements, files, and documentation (do not use "Structura").

## Repository Structure

```
Structura2/
├── app.R              # Main Shiny application (UI + Server with inlined semDiagram)
├── help.md            # User-facing help documentation
├── export_shinylive.R # Script to export the app as a static ShinyLive site
├── serve_site.py      # Python-only launcher for site/ (bundled in Structura2-offline.zip by deploy.yml)
├── run_lan.R          # LAN launcher: serves app.R on 0.0.0.0 and restarts it when the app process stops
├── host/              # Loading overlay for the static site (splash.css/html/js), injected into index.html by export_shinylive.R
├── www/
│   ├── favicon.ico    # Browser tab icon
│   ├── logo.png       # Application logo (small; shown at 40 px)
│   ├── hpcc-js/       # graphviz.umd.js (wasm embedded); hosted at site/hpcc-js/ in the static site, not in app.json
│   └── style.css      # Custom CSS overrides
├── test_webr/         # Minimal test app for WebR compatibility verification (local only, git-ignored)
├── tests/             # R scripts for edge cases, helpers and strategy comparisons
├── test_browser/      # Node/Puppeteer scripts for browser checks and startup measurement
├── test_*.csv         # Sample CSVs (UTF-8, Shift-JIS, 50 variables) read by test_browser scripts via relative paths; do not move
├── .github/workflows/deploy.yml  # GitHub Pages deployment (ShinyLive export on push to main)
├── AGENT.md           # This file: agent guidelines (all AI models)
├── GEMINI.md          # Gemini-specific agent guidelines
├── CLAUDE.md          # Claude-specific agent guidelines
├── LICENSE            # MIT License
├── image.png          # Screenshot shown in README.md
└── README.md          # Project readme
```

`site/` (static ShinyLive output) is generated and git-ignored. `export_shinylive.R` stages the clean app source in
`tempdir()` (`Structura2_app_source`) and deletes it after the export; the old `app_source/` folder in the project
root is no longer used (it is still listed in `.gitignore`).

## Key Dependencies

| Package | Source | Role |
|---------|--------|------|
| `shiny` | CRAN | Core web framework |
| `shinyjs` | CRAN | JavaScript interop (show/hide elements) |
| `DT` | CRAN | Interactive data tables |
| `rhandsontable` | CRAN | Editable spreadsheet-like tables (measurement/structural model) |
| `lavaan` | CRAN | SEM engine |
| `regsem` | CRAN | Optional: Regularized SEM strategy; deferred in the static site and loaded on first use (`ensure_regsem_loaded()`) |
| `@hpcc-js/wasm` | Local (`www/hpcc-js/`) | Browser-side WebAssembly Graphviz path diagram rendering; served locally at runtime, downloaded from the CDN by `export_shinylive.R` only when the file is missing |
| `markdown` | CRAN | Build-time pre-render of help.md to `help.html` (`export_shinylive.R`), and Help-tab fallback in local runs |
| (Browser JS) | Built-in | HTML5 FileReader and TextDecoder for auto encoding detection |
| `semDiagram` | Inlined (app.R) | SEM path diagram builder (outputs DOT format) |

## WebR / ShinyLive Constraints

When modifying this app, keep these WebR limitations in mind:

1. **No source compilation**: Only pre-compiled WASM binaries can be used. Packages must be available at `repo.r-wasm.org` or R-universe.
2. **Limited locale support**: `Sys.setlocale()` does not work. The environment is fixed to "C" locale.
3. **Browser memory constraints**: Large file uploads are limited by browser tab memory.
4. **No system binaries**: Graphviz `dot` engine is not required on the server since rendering is offloaded to the client browser via `@hpcc-js/wasm`.

## Error Handling Policy

**All user-facing operations must be wrapped in `tryCatch` to prevent app crashes.** This is especially critical for:

- CSV file upload and parsing
- Data transformation (log10, one-hot encoding, standardization)
- `lavaan` model fitting
- Path diagram rendering
- Any operation that depends on user-supplied data

When an error occurs, display a user-friendly message instead of crashing the application.
Never let an unhandled error crash the Shiny app, and make the message actionable (suggest a specific fix).

## Code Style

- Use consistent R coding style: `snake_case` for variable and function names.
- Preserve all existing comments and docstrings unless they are directly contradicted by a code change.
- When modifying `app.R`, maintain the existing section structure (marked with `# ---- Section Name ----` comments).

## Testing

- Always use port **8100** for local Shiny runs, tests and browser automation scripts (do not use 8080).
- Before making changes to core functionality, verify that the current app runs without errors using `shiny::runApp(".", port = 8100)`.
- After making changes, test with edge-case data (empty CSV, constant columns, perfect multicollinearity).

## Build Instructions

### Local Development (Standard R)
```r
shiny::runApp(".", port = 8100)
```

### Static Site Export (ShinyLive)
```r
source("export_shinylive.R")
```
This generates a `site/` directory with static HTML/JS/WASM assets.

Startup-time design of the static site (keep these in mind when changing `app.R` or the export script):

- **Progress overlay**: `host/splash.*` is injected into `site/index.html`. It shows real milestones: the WebR worker is hooked in the host page, and `app.R` reports stages (`report_startup_stage()`) through a `BroadcastChannel` named `structura-progress`; `structura-ready` / `structura-error` arrive via `postMessage`. Add new milestones in both `host/splash.js` (`MILESTONES`) and `app.R`. Exception: `lavaan_loaded` is reported by `app.R` but intentionally not in `MILESTONES` (it is reported after the first paint, once lavaan is attached; `test_browser/measure_deployed.js` uses it).
- **Small `app.json`**: `graphviz.umd.js` is copied to `site/hpcc-js/` instead of being bundled (bundled files are served through the slow R/webR HTTP emulation). Keep `www/` assets small.
- **Deferred packages**: regsem and its dependencies are removed from `metadata.rds` after export and listed in `packages/deferred.txt`; `ensure_regsem_loaded()` fetches them on first use. ShinyLive scans `app.R` for literal package names (`library()`, `pkg::`, `requireNamespace("pkg")`, ...) and installs them at startup, so regsem must only be referenced through `regsem_pkg` (a dynamically built name). A build-only hint file (`_build_deps_hint.R`) makes the export bundle regsem and is stripped from `app.json`.

- **Stub `app.R` in the bundle**: `export_shinylive.R` bundles the real application as `structura_app.Rsrc` behind a small generated `app.R` (literal `library()` lines + `source()`). ShinyLive runs `renv::dependencies()` over the app directory on every startup inside WebR; scanning the full ~5,000-line `app.R` cost about 2 s. Local `shiny::runApp(".")` is unaffected and still uses the real `app.R`.
- **sass shared library is skipped**: shiny requires bslib, which imports sass, and `dyn.load()` of sass's 2.3 MB `sass.so` costs 6-10 s in WebR (compilation of a large WebAssembly side module). `skip_sass_native_library()` in `app.R` puts a copy of sass without `libs/` (and without native routines in `Meta/nsInfo.rds`) first on `.libPaths()`. The app never compiles Sass (default Bootstrap 3 theme only); do not add `bslib::bs_theme()`/custom themes without removing this patch. Avoid literal `"sass"` calls such as `system.file(package = "sass")` (ShinyLive would treat sass as an app dependency); the name is built dynamically.
- **lavaan loads after the first paint**: `library(lavaan)` and the lavaan option-cache patch run in `session$onFlushed()` right after the Load Data dialog is shown (R is single-threaded, so clicks made meanwhile are queued until lavaan is attached). Do not touch `lavaan:::` at top level of `app.R`.
- **Mounted vs. loaded packages**: ShinyLive mounts every bundled package at startup, but several are never loaded. `export_shinylive.R` mounts only the dependency closure of the eager roots (`shinyjs`, `DT`, `rhandsontable`, `lavaan`) and defers the rest: `never_loaded` (`knitr`, `rmarkdown`, `evaluate`, `highr`, `tinytex`; Imports of htmlwidgets) is cut from that closure; `markdown` is deferred because it is not an eager root (the Help tab is pre-rendered to `help.html` at build time; `app.R` falls back to `includeMarkdown("help.md")` when `help.html` is absent, i.e. in local runs); packages reachable only through deferred ones, such as `litedown` and `xfun`, are deferred with them. The stub `app.R` must not list any deferred package: ShinyLive would `webr::install()` it from the CDN on every start, so the export aborts the deferral if that happens. Check with `loadedNamespaces()` before adding a package to `never_loaded`.
- **Parallel prefetch does not help**: fetching the startup files from the host page while the worker downloads them doubled the transferred bytes (the HTTP cache does not let the worker join an in-flight download) and made cold starts 12-30 s slower in the throttled test, so it was not adopted. Revalidating the ~35 startup files after `max-age` expiry costs only ~3.5 s sequentially.
- **Download time dominates on GitHub Pages**: a cold start transfers about 45 MB (R.wasm, `library.data.gz`, 21 eager package images). Measured throughput from GitHub Pages was only about 1-1.5 MB/s in total (parallel downloads did not help), so a cold start took 1-2.5 minutes, whereas webr.r-wasm.org served the same R.wasm at about 8 MB/s. `Cache-Control: max-age=600` also makes revisits after 10 minutes revalidate every file. The remaining levers are fewer bytes (package slimming) or a host with faster/longer-cached delivery.
- **Measuring startup**: `node test_browser/throttled_server.js [dir] [port] [KB/s] [latencyMs]` (default port 8100) serves a built site like GitHub Pages (shared 1.4 MB/s, 80 ms latency, `max-age=600`, ETag/304, gzip) for reproducible network-bound comparisons. `node test_browser/measure_deployed.js [baseUrl] [coldRuns]` prints per-stage times. Wall-clock times swing several times with machine load (WebAssembly compilation is the sensitive part), so compare builds by alternating runs in one session and look at stage deltas.

### Serving the Static Site Locally
```bash
python -m http.server 8100 --directory site
```

Or `python serve_site.py` (standard library only; opens the browser, falls back to the next free port).
The deploy workflow also zips `site/` with `serve_site.py` and publishes it as `Structura2-offline.zip` on the
`offline-latest` GitHub release, so the app can be downloaded and run with Python alone (no R).
