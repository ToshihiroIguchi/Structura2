# Unit tests for the data-load helpers: log column naming, the version-tagged row filter and the zero-variance
# pre-check. Run: Rscript tests/test_data_reload_helpers.R   (from the project root)
suppressMessages(library(lavaan))
exprs <- parse("app.R")
wanted <- c("log_column_names", "preprocess_columns", "display_column_choices", "is_constant_col",
            "apply_row_filter", "diagnose_fit_inputs", "fmt_var_list", "%||%")
for (e in exprs) {
  if (is.call(e) && identical(e[[1]], as.name("<-")) && as.character(e[[2]]) %in% wanted) eval(e)
}
ok <- function(cond, msg) { cat(if (isTRUE(cond)) "PASS" else "FAIL", "-", msg, "\n"); if (!isTRUE(cond)) quit(status = 1) }

# --- log transform never overwrites an existing log_<name> column
d <- data.frame(x = c(1, 10, 100), log_x = c(7, 8, 9), y = c(2, 3, 4))
ok(identical(unname(log_column_names(names(d), "x")), "log_x.1"), "log names: clash gets a unique suffix")
ok(identical(unname(log_column_names(names(d), "y")), "log_y"), "log names: no clash keeps log_<name>")
p <- preprocess_columns(d, "x")
ok(identical(names(p), c("log_x.1", "log_x", "y")), "preprocess: renamed in place, existing log_x kept")
ok(identical(p$log_x, d$log_x) && isTRUE(all.equal(p$log_x.1, log10(d$x))), "preprocess: original log_x data is not lost")
ok(identical(display_column_choices(p, d, "x")$default, c("log_x", "y", "log_x.1")),
   "display choices: default includes the uniquely named log column and the existing log_x")
p2 <- preprocess_columns(d, c("x", "log_x"))
ok(identical(names(p2), c("log_x", "log_log_x", "y")), "preprocess: transforming both x and log_x")

# --- row filter applies only to the dataset it was reported for
df <- data.frame(a = 1:5)
ok(identical(apply_row_filter(df, NULL, 1L), df), "row filter: none yet -> all rows")
ok(identical(apply_row_filter(df, list(version = 1L, idx = c(2, 4)), 1L)$a, c(2L, 4L)), "row filter: current version applies")
ok(identical(apply_row_filter(df, list(version = 1L, idx = c(2, 4)), 2L), df), "row filter: stale version ignored")
ok(identical(apply_row_filter(df, list(version = 2L, idx = c(2, 9)), 2L), df), "row filter: out-of-range index ignored")
ok(nrow(apply_row_filter(df, list(version = 2L, idx = numeric(0)), 2L)) == 0, "row filter: a filter matching no rows is kept")

# --- zero-variance model variables are reported as a data problem
hs <- HolzingerSwineford1939[, paste0("x", 1:6)]
hs$x3 <- 4
syn <- "f1 =~ x1 + x2 + x3\nf2 =~ x4 + x5 + x6"
m <- diagnose_fit_inputs(syn, hs, "listwise", FALSE)
ok(identical(attr(m, "kind"), "data") && length(m) == 1 && grepl("no variance", m) && grepl("x3", m),
   "diagnose: constant model variable is named")
hs2 <- HolzingerSwineford1939[, paste0("x", 1:6)]
ok(length(diagnose_fit_inputs(syn, hs2, "listwise", FALSE)) == 0, "diagnose: normal data passes")
hs2$x7 <- 1
ok(length(diagnose_fit_inputs(syn, hs2, "listwise", FALSE)) == 0, "diagnose: constant column outside the model is ignored")

cat("All data-reload helper tests passed.\n")
