forecasts <- pred
forecasts$date <- as.Date(forecasts$date)
stopifnot(nrow(forecasts) == 92,
          all(forecasts$date == seq(as.Date("2019-01-01"), by = "month", length.out = 92)))
models <- c("naive", "seasonal_naive", "regression", "regression_wsts",
            "sarima", "sarima_wsts", "ets", "ets_constant", "ets_wsts")
labels <- c("Naive", "Seasonal naive", "Regression", "Regression + WSTS",
            "SARIMA", "SARIMA + WSTS", "ETS", "ETS + constant", "ETS + WSTS")
stopifnot(all(is.finite(as.matrix(forecasts[c("actual", models)]))))
absolute_errors <- abs(sweep(as.matrix(forecasts[models]), 1, forecasts$actual))
write.csv(data.frame(date = forecasts$date, absolute_errors),
          "monthly_absolute_errors_all_models.csv", row.names = FALSE)

# Rank months by the median absolute error across the nine forecasts.
# Remove the same months from every model, keeping the original forecasts fixed.
month_difficulty <- apply(absolute_errors, 1, median)
hardest_months <- order(-month_difficulty, forecasts$date)[1:10]
mae_excluding <- function(n) colMeans(absolute_errors[-head(hardest_months, n), , drop = FALSE])
tail_share <- function(e) sum(head(sort(e, decreasing = TRUE), 5)) / sum(e)
results <- data.frame(
  model = labels,
  full_mae = colMeans(absolute_errors),
  median_absolute_error = apply(absolute_errors, 2, median),
  months_beating_sarima_wsts = colSums(absolute_errors < absolute_errors[, "sarima_wsts"]),
  p90_absolute_error = apply(absolute_errors, 2, quantile, probs = .9),
  share_of_total_error_from_own_5_worst_pct = 100 * apply(absolute_errors, 2, tail_share),
  mae_excluding_common_5 = mae_excluding(5),
  mae_excluding_common_10 = mae_excluding(10),
  row.names = NULL
)
write.csv(results, "model_error_sensitivity.csv", row.names = FALSE)
write.csv(data.frame(date = forecasts$date[hardest_months],
                     median_error_across_models = month_difficulty[hardest_months]),
          "common_high_error_months.csv", row.names = FALSE)

png("figure7_monthly_errors_all_models.png", width = 1950, height = 1510, res = 190)
par(mfrow = c(3,3), mar = c(2.3, 3.7, 2.9, .6), oma = c(2, 0, 2.9, .3),
    las = 1, bty = "l", mgp = c(2.2, .55, 0))
ticks <- as.Date(paste0(c(2019, 2022, 2025), "-01-01"))
maximum_error <- max(absolute_errors)
for (i in seq_along(models)) {
  error <- absolute_errors[, i]
  plot(forecasts$date, error, type = "n", xaxt = "n", xlab = "",
       ylab = if (i %% 3 == 1) "US$ million" else "", ylim = c(0, maximum_error))
  grid(nx = NA, ny = NULL, col = "#e3e8eb")
  lines(forecasts$date, error, col = "#126873", lwd = 1.4)
  abline(h = median(error), col = "#26323b", lty = 2)
  marks <- head(hardest_months, 5)
  points(forecasts$date[marks], error[marks], col = "#a45025", pch = 16, cex = .8)
  axis(1, at = ticks, labels = format(ticks, "%Y"), cex.axis = .85)
  title(labels[i], adj = 0, cex.main = 1)
}
mtext("Monthly absolute forecast errors by model", outer = TRUE, side = 3,
      line = .9, cex = 1.2, font = 2)
mtext("Dashed line: model median. Orange dots: five shared high-error months.",
      outer = TRUE, side = 1, line = .5, cex = .85)
dev.off()
print(results, digits = 6, row.names = FALSE)
print(forecasts$date[hardest_months])
