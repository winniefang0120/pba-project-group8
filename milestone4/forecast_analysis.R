# Milestone 4: compare monthly Taiwan IC export forecasts.
# Run from the Group8 folder: source("milestone4/forecast_analysis.R")

d <- read.csv("Milestone3_Team_Package/data_clean/monthly_data.csv")
d$date <- as.Date(d$date)
d <- d[order(d$date), ]
expected_dates <- seq(min(d$date), max(d$date), by = "month")
stopifnot(identical(d$date, expected_dates), !anyDuplicated(d$date))

# Use only the observation one month or twelve months before the target.
n <- nrow(d)
d$export_lag1 <- c(NA_real_, head(d$taiwan_export_musd, -1))
d$export_lag12 <- c(rep(NA_real_, 12), head(d$taiwan_export_musd, -12))
d$month <- factor(format(d$date, "%m"), levels = sprintf("%02d", 1:12))
train <- subset(d, date < as.Date("2019-01-01") &
                  !is.na(export_lag1) & !is.na(wsts_apac_lag2_musd))
test <- subset(d, date >= as.Date("2019-01-01") & date <= as.Date("2026-08-01"))
stopifnot(nrow(test) == 92L, !anyNA(test[c("taiwan_export_musd", "export_lag1", "export_lag12", "wsts_apac_lag2_musd")]))

# Coefficients are fitted once using the training period only.
m1 <- lm(taiwan_export_musd ~ export_lag1 + month, data = train)
m2 <- lm(taiwan_export_musd ~ export_lag1 + wsts_apac_lag2_musd + month, data = train)
pred <- data.frame(date = test$date, actual = test$taiwan_export_musd,
                   naive = test$export_lag1, seasonal_naive = test$export_lag12,
                   model_1 = as.numeric(predict(m1, newdata = test)),
                   model_2 = as.numeric(predict(m2, newdata = test)))
stopifnot(!anyNA(pred))
mae <- vapply(pred[c("naive", "seasonal_naive", "model_1", "model_2")],
              function(x) mean(abs(pred$actual - x)), numeric(1))
results <- data.frame(method = c("Naive", "Seasonal naive", "Regression 1", "Regression 2 + WSTS"),
                      test_months = nrow(test), mae_million_usd = as.numeric(mae))
print(results, row.names = FALSE, digits = 8)
cat("Training months:", nrow(train), "from", as.character(min(train$date)), "to", as.character(max(train$date)), "\n")
cat("Test months:", nrow(test), "from", as.character(min(test$date)), "to", as.character(max(test$date)), "\n")
cat("MAE model 1 minus model 2:", unname(mae["model_1"] - mae["model_2"]), "million USD\n")
cat("Percent change in MAE vs model 1:", unname((mae["model_2"] / mae["model_1"] - 1) * 100), "%\n")
