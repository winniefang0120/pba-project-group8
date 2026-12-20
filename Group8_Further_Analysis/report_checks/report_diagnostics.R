library(forecast)
d <- read.csv("../monthly_data.csv")
p <- pred
p$date <- as.Date(p$date)
stopifnot(nrow(p) == 92, all(p$date == seq(as.Date("2019-01-01"), by = "month", length.out = 92)))
train <- subset(d, date >= "1989-02-01" & date <= "2018-12-01")
y <- ts(train$taiwan_export_musd, start = c(1989, 2), frequency = 12)
wsts <- matrix(train$wsts_apac_lag2_musd, ncol = 1,
               dimnames = list(NULL, "wsts_lag2"))
orders <- rbind(c(0,1,1,0,1,1), c(1,1,0,0,1,1), c(1,1,1,0,1,1), c(0,1,1,1,1,0))
fits <- lapply(list(NULL, wsts), function(x) {
  lapply(seq_len(nrow(orders)), function(i) {
    order <- orders[i, ]
    Arima(y, order = order[1:3], seasonal = order[4:6], xreg = x)
  })
})
diagnostics <- data.frame(
  model = apply(orders, 1, function(z) sprintf("(%s)(%s)[12]", paste(z[1:3], collapse=","), paste(z[4:6], collapse=","))),
  aicc_without_wsts = vapply(fits[[1]], function(f) f$aicc, numeric(1)),
  aicc_with_wsts = vapply(fits[[2]], function(f) f$aicc, numeric(1))
)
write.csv(diagnostics, "sarima_training_aicc.csv", row.names = FALSE)
residual_tests <- lapply(fits, function(f) Box.test(na.omit(residuals(f[[1]])), lag = 24, type = "Ljung-Box", fitdf = 2))
write.csv(data.frame(
  model = c("SARIMA", "SARIMA + WSTS"),
  statistic = vapply(residual_tests, function(x) unname(x$statistic), numeric(1)),
  df = vapply(residual_tests, function(x) unname(x$parameter), numeric(1)),
  p_value = vapply(residual_tests, function(x) x$p.value, numeric(1))
), "sarima_residual_tests.csv", row.names = FALSE)
print(residual_tests)

error_base <- p$actual - p$sarima
error_wsts <- p$actual - p$sarima_wsts
gain <- abs(error_base) - abs(error_wsts)
year <- format(p$date, "%Y")
annual <- data.frame(
  year = unique(year), months = as.integer(table(year)),
  mean_gain = as.numeric(tapply(gain, year, mean)),
  months_improved = as.integer(tapply(gain > 0, year, sum))
)
write.csv(annual, "sarima_annual_improvement.csv", row.names = FALSE)

# Circular blocks preserve the order of nearby monthly differences.
bootstrap_means <- function(x, block, reps = 10000) {
  n <- length(x)
  replicate(reps, {
    starts <- sample.int(n, ceiling(n / block), replace = TRUE)
    indexes <- as.vector(outer(0:(block - 1), starts, "+"))
    mean(x[((indexes - 1) %% n + 1)[seq_len(n)]])
  })
}
set.seed(20261220)
inference <- do.call(rbind, lapply(c(6, 12, 18), function(block) {
  ci <- quantile(bootstrap_means(gain, block), c(.025, .975), names = FALSE)
  null <- bootstrap_means(gain - mean(gain), block)
  data.frame(block_months = block, lower = ci[1], upper = ci[2],
             p_value = (1 + sum(abs(null) >= abs(mean(gain)))) / (1 + length(null)))
}))
write.csv(inference, "sarima_bootstrap.csv", row.names = FALSE)
print(c(mean_gain = mean(gain), wins = sum(gain > 0), before_2026 = mean(gain[year < "2026"]),
        share_2026 = sum(gain[year == "2026"]) / sum(gain)))

base_col <- "#A45025"
wsts_col <- "#126873"
actual_col <- "#26323B"
axis_dates <- as.Date(paste0(2019:2026, "-01-01"))
date_axis <- function(labels = TRUE) {
  axis(1, at = axis_dates, labels = if (labels) 2019:2026 else FALSE)
}
png("figure4_sarima_forecasts_and_errors.png", width = 1800, height = 1220, res = 210)
par(mfrow = c(2,1), mar = c(2, 5, 2.8, 1), las = 1, bty = "l", mgp = c(3.1,.7,0))
plot(p$date, p$actual, type = "n", xaxt = "n", ylab = "US$ million", xlab = "",
     ylim = range(p[c("actual","sarima","sarima_wsts")]))
grid(nx = NA, ny = NULL, col = "#E2E7EA")
lines(p$date, p$actual, col = actual_col, lwd = 2.4)
lines(p$date, p$sarima, col = base_col, lty = 2, lwd = 1.8)
lines(p$date, p$sarima_wsts, col = wsts_col, lwd = 1.9)
date_axis(FALSE)
title("(a) Actual exports and one-month-ahead forecasts", adj = 0)
legend("topleft", c("Actual", "SARIMA", "SARIMA + WSTS"), col = c(actual_col, base_col, wsts_col),
       lty = c(1,2,1), lwd = 2, bty = "n", cex = .9, horiz = TRUE)
plot(p$date, error_base, type = "n", xaxt = "n", xlab = "", ylab = "US$ million",
     ylim = range(c(error_base, error_wsts, 0)))
grid(nx = NA, ny = NULL, col = "#E2E7EA")
abline(h = 0, col = "#555555")
lines(p$date, error_base, col = base_col, lty = 2, lwd = 1.8)
lines(p$date, error_wsts, col = wsts_col, lwd = 1.9)
date_axis()
title("(b) Signed forecast errors (actual minus forecast)", adj = 0)
dev.off()

png("figure5_wsts_monthly_improvement.png", width = 1800, height = 640, res = 210)
par(mar = c(3, 5, 1, 1), las = 1, bty = "l", mgp = c(3.1,.7,0))
plot(p$date, gain, type = "n", xaxt = "n", xlab = "", ylab = "Error reduction (US$ million)")
grid(nx = NA, ny = NULL, col = "#E2E7EA")
abline(h = 0, col = "#555555")
segments(p$date, 0, p$date, gain, col = ifelse(gain > 0, wsts_col, base_col), lwd = 2)
date_axis()
dev.off()

png("figure6_sarima_residual_acf.png", width = 1700, height = 580, res = 190)
par(mfrow = c(1,2), mar = c(4,4,3.3,1), bty = "l")
acf(as.numeric(na.omit(residuals(fits[[1]][[1]]))), lag.max = 24, ylim = c(-0.26, 0.26), main = "SARIMA", xlab = "Lag (months)")
acf(as.numeric(na.omit(residuals(fits[[2]][[1]]))), lag.max = 24, ylim = c(-0.26, 0.26), main = "SARIMA + WSTS", xlab = "Lag (months)")
dev.off()
