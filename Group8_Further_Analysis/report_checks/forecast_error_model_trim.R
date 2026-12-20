p <- pred
p$date <- as.Date(p$date)
models <- c("naive", "seasonal_naive", "regression", "regression_wsts",
            "sarima", "sarima_wsts", "ets", "ets_constant", "ets_wsts")
labels <- c("Naive", "Seasonal naive", "Regression", "Regression + WSTS",
            "SARIMA", "SARIMA + WSTS", "ETS", "ETS + constant", "ETS + WSTS")
stopifnot(nrow(p) == 92, !anyDuplicated(p$date),
          all(is.finite(as.matrix(p[c("actual", models)]))))
errors <- abs(sweep(as.matrix(p[models]), 1, p$actual, "-"))
ranked <- lapply(seq_along(models), function(i) order(-errors[, i], p$date))
trimmed_mae <- function(n) {
  vapply(seq_along(models), function(i) mean(errors[-head(ranked[[i]], n), i]), numeric(1))
}
summary <- data.frame(model = labels, full_mae = colMeans(errors),
                      mae_excluding_own_5 = trimmed_mae(5),
                      mae_excluding_own_10 = trimmed_mae(10),
                      row.names = NULL)
removed <- do.call(rbind, lapply(seq_along(models), function(i) {
  idx <- head(ranked[[i]], 10)
  data.frame(model = labels[i], error_rank = seq_along(idx), date = p$date[idx],
             absolute_error_musd = errors[idx, i], excluded_in_top_5 = seq_along(idx) <= 5)
}))
write.csv(summary, "model_specific_trimmed_mae.csv", row.names = FALSE)
write.csv(removed, "model_specific_excluded_months.csv", row.names = FALSE)

png("figure8_model_specific_high_error_months.png", width = 1950, height = 1510, res = 190)
par(mfrow = c(3, 3), mar = c(2.3, 3.7, 2.9, .6), oma = c(2, 0, 2.9, .3),
    las = 1, bty = "l", mgp = c(2.2, .55, 0))
ticks <- as.Date(paste0(c(2019, 2022, 2025), "-01-01"))
for (i in seq_along(models)) {
  e <- errors[, i]
  top5 <- ranked[[i]][1:5]
  next5 <- ranked[[i]][6:10]
  plot(p$date, e, type = "n", xaxt = "n", xlab = "",
       ylab = if (i %% 3 == 1) "US$ million" else "", ylim = c(0, max(errors)))
  grid(nx = NA, ny = NULL, col = "#e3e8eb")
  lines(p$date, e, col = "#126873", lwd = 1.4)
  points(p$date[top5], e[top5], col = "#a45025", pch = 16)
  points(p$date[next5], e[next5], col = "#a45025", pch = 1)
  axis(1, at = ticks, labels = format(ticks, "%Y"), cex.axis = .85)
  title(labels[i], adj = 0, cex.main = 1)
}
mtext("Highest-error months by forecast model", outer = TRUE, side = 3,
      line = .9, cex = 1.2, font = 2)
mtext("Solid dots: five largest errors. Open dots: sixth to tenth largest errors.",
      outer = TRUE, side = 1, line = .5, cex = .85)
dev.off()
print(summary, digits = 8, row.names = FALSE)
for (metric in names(summary)[-1]) print(summary$model[order(summary[[metric]])])
print(subset(removed, model %in% c("SARIMA", "SARIMA + WSTS") & excluded_in_top_5))
