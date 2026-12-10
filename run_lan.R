# Structura2 LAN launcher with automatic restart.
#
# Serves Structura2 as a regular Shiny app to the local network and restarts it whenever the
# app process stops (crash, out-of-memory, killed process, ...).
#
# Usage (from the Structura2 folder):
#   Rscript run_lan.R [port] [--log=FILE]
#     port        first argument, default 8100
#     --log=FILE  append all output (launcher and app) to FILE instead of the console;
#                 used for the scheduled task, where no console is watched
# Stop with Ctrl+C (or close the console window / end the scheduled task).
#
# The supervisor (this script) only starts and watches a child Rscript process that runs the app,
# so an error or crash inside the app never takes the supervisor down with it. On Windows, R runs
# the child inside a job object, so ending the supervisor also ends the app.
#
# Limitation: a running but unresponsive app (e.g. a very long computation) is not restarted,
# because long Auto-Optimize runs legitimately block the R process for minutes.

# ---- Settings ----
args <- commandArgs(trailingOnly = TRUE)
log_arg <- grep("^--log=", args, value = TRUE)
log_file <- if (length(log_arg) > 0) sub("^--log=", "", log_arg[1]) else ""
args <- setdiff(args, log_arg)

port <- if (length(args) >= 1) suppressWarnings(as.integer(args[1])) else 8100L
if (is.na(port) || port < 1L || port > 65535L) {
  stop("The port must be a number between 1 and 65535, e.g. Rscript run_lan.R 8100")
}

restart_delay_s   <- 5    # wait before restarting after a stop
quick_exit_s      <- 30   # a run shorter than this counts as a failed start
quick_exit_limit  <- 5    # after this many failed starts in a row ...
long_delay_s      <- 60   # ... wait this long between attempts instead
log_max_bytes     <- 10 * 1024^2  # rotate the log file (to FILE.old) above this size at start

# ---- Helpers ----
log_line <- function(...) {
  line <- paste0(format(Sys.time(), "[%Y-%m-%d %H:%M:%S] "), ..., "\n")
  if (nzchar(log_file)) {
    cat(line, file = log_file, append = TRUE)
  } else {
    cat(line)
    flush(stdout())
  }
}

# Folder that contains app.R: the folder of this script, or the working directory when the
# script is source()d from an R console.
find_app_dir <- function() {
  file_arg <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  # R encodes spaces in the --file= path as "~+~".
  script_path <- if (length(file_arg) > 0) gsub("~+~", " ", sub("^--file=", "", file_arg[1]), fixed = TRUE)
  candidates <- c(
    if (!is.null(script_path)) dirname(normalizePath(script_path, mustWork = FALSE)),
    getwd()
  )
  for (d in candidates) {
    if (file.exists(file.path(d, "app.R"))) return(normalizePath(d))
  }
  stop("app.R was not found. Run this script from the Structura2 folder: Rscript run_lan.R")
}

# Quote a path for the command line (paths may contain spaces).
quote_arg <- function(x) {
  shQuote(x, type = if (.Platform$OS.type == "windows") "cmd" else "sh")
}

# TRUE when something already accepts connections on the port (e.g. a second launcher).
port_in_use <- function(port) {
  con <- tryCatch(
    suppressWarnings(socketConnection("127.0.0.1", port, open = "r+", blocking = TRUE, timeout = 2)),
    error = function(e) NULL
  )
  if (is.null(con)) return(FALSE)
  close(con)
  TRUE
}

# IPv4 addresses other devices can use (best effort, display only).
lan_addresses <- function() {
  out <- tryCatch({
    if (.Platform$OS.type == "windows") {
      # ipconfig prints in the console code page (e.g. CP932); match bytes, the parts we need are ASCII.
      lines <- system2("ipconfig", stdout = TRUE, stderr = FALSE)
      lines <- lines[grepl("IPv4", lines, useBytes = TRUE)]
      regmatches(lines, regexpr("([0-9]{1,3}\\.){3}[0-9]{1,3}", lines, useBytes = TRUE))
    } else if (nzchar(Sys.which("hostname")) && Sys.info()[["sysname"]] == "Linux") {
      strsplit(trimws(system2("hostname", "-I", stdout = TRUE, stderr = FALSE)), "\\s+")[[1]]
    } else {
      character(0)
    }
  }, error = function(e) character(0))
  out <- unique(out[grepl("^([0-9]{1,3}\\.){3}[0-9]{1,3}$", out)])
  out[!startsWith(out, "127.") & !startsWith(out, "169.254.")]
}

# ---- Child process script ----
# Binding to 0.0.0.0 keeps the app reachable when the PC's LAN address changes (DHCP, Wi-Fi
# reconnects), unlike binding to one fixed address. With --log, the child appends its own
# output to the log file (system2() could only overwrite it).
child_code <- c(
  "a <- commandArgs(trailingOnly = TRUE)",
  "if (length(a) >= 3 && nzchar(a[3])) {",
  "  log_con <- file(a[3], open = 'a')",
  "  sink(log_con); sink(log_con, type = 'message')",
  "}",
  "shiny::runApp(a[1], host = '0.0.0.0', port = as.integer(a[2]), launch.browser = FALSE)"
)
child_script <- file.path(tempdir(), "structura2_lan_app.R")

# ---- Supervisor loop ----
app_dir <- find_app_dir()
if (nzchar(log_file)) {
  log_file <- normalizePath(log_file, mustWork = FALSE)
  if (file.exists(log_file) && file.size(log_file) > log_max_bytes) {
    file.rename(log_file, paste0(log_file, ".old"))
  }
}
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")

log_line("Structura2 LAN launcher: serving ", app_dir, " on port ", port)
addrs <- lan_addresses()
if (length(addrs) > 0) {
  log_line("Open from other devices: ", paste0("http://", addrs, ":", port, "/", collapse = "  "))
} else {
  log_line("Open from other devices: http://<this PC's IP address>:", port, "/")
}
log_line("If other devices cannot connect, allow inbound TCP port ", port, " in the firewall.")
log_line("Press Ctrl+C to stop.")

quick_exits <- 0L
repeat {
  if (port_in_use(port)) {
    log_line("Port ", port, " is already in use (is Structura2 already running?). ",
             "Stop the other program or pass another port: Rscript run_lan.R 8200")
    status <- NA
    ran_s <- 0
  } else {
    started <- Sys.time()
    log_line("Starting the app (", rscript, ")")
    status <- tryCatch(
      {
        # Rewritten every time: temp-file cleaners may delete it (or the whole temp folder) while
        # the launcher runs for weeks. Kept inside tryCatch so a write error never ends the launcher.
        dir.create(dirname(child_script), recursive = TRUE, showWarnings = FALSE)
        writeLines(child_code, child_script)
        system2(rscript, c(quote_arg(child_script), quote_arg(app_dir), port,
                           if (nzchar(log_file)) quote_arg(log_file)))
      },
      error = function(e) {
        log_line("Could not start the app: ", conditionMessage(e), " (script: ", child_script, ")")
        NA
      }
    )
    ran_s <- as.numeric(difftime(Sys.time(), started, units = "secs"))
    log_line(sprintf("The app stopped (exit status %s) after %.0f s.", status, ran_s))
  }

  quick_exits <- if (ran_s < quick_exit_s) quick_exits + 1L else 0L
  delay <- restart_delay_s
  if (quick_exits >= quick_exit_limit) {
    delay <- long_delay_s
    log_line("The app failed to start ", quick_exits, " times in a row. Check the messages above ",
             "(port ", port, " already in use? missing packages?).")
  }
  log_line("Restarting in ", delay, " s ...")
  Sys.sleep(delay)
}
