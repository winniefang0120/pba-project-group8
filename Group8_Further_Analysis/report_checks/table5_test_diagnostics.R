# Run through ../run_report_checks.R after the one-month-ahead forecasts are made.
# Table 5 uses absolute errors and differences in absolute errors.
if (!requireNamespace("lmtest", quietly = TRUE)) {
  stop("Install the lmtest package to reproduce Table 5.")
}
stopifnot(nrow(pred) == 92, !anyNA(pred[c("actual", "regression", "regression_wsts",
                                           "sarima", "sarima_wsts", "ets", "ets_wsts")]))
error <- function(model) abs(pred$actual - pred[[model]])
series <- list(
  "Regression (no WSTS) |e|" = error("regression"),
  "SARIMA (no WSTS) |e|" = error("sarima"),
  "SARIMA + WSTS |e|" = error("sarima_wsts"),
  "ETS(M,A,M) |e|" = error("ets"),
  "Diff: Reg + WSTS - Reg" = error("regression_wsts") - error("regression"),
  "Diff: SARIMA + WSTS - SARIMA" = error("sarima_wsts") - error("sarima"),
  "Diff: ETS + WSTS - ETS" = error("ets_wsts") - error("ets")
)
table5 <- do.call(rbind, lapply(names(series), function(name) {
  x <- series[[name]]
  lb6 <- Box.test(x, lag = 6, type = "Ljung-Box")
  lb12 <- Box.test(x, lag = 12, type = "Ljung-Box")
  bp <- lmtest::bptest(x ~ seq_along(x))
  sw <- shapiro.test(x)
  data.frame(series = name, lb6 = unname(lb6$statistic), lb6_p = lb6$p.value,
             lb12 = unname(lb12$statistic), lb12_p = lb12$p.value,
             bp = unname(bp$statistic), bp_p = bp$p.value,
             shapiro_w = unname(sw$statistic), shapiro_p = sw$p.value)
}))
write.csv(table5, "table5_test_diagnostics.csv", row.names = FALSE)
print(table5, row.names = FALSE)
