# Final report forecast checks

We compare nine forecasts of Taiwan's monthly IC exports on the same 92 months, from January 2019 through August 2026. The main result uses every test month. Every error and MAE below is in millions of US dollars.

## Main result and uncertainty

Seasonal ARIMA with WSTS has the lowest MAE in the full test period (813.00), compared with 832.00 for the same model without WSTS. The mean paired reduction in absolute error is 19.01, or 2.3%. Adding WSTS helps in 47 of 92 months. January–August 2026 accounts for about 93% of the net error reduction. The average reduction through December 2025 is 1.40.

A 12-month circular block bootstrap with 10,000 draws gives a 95% interval of −5.01 to 54.67 and a two-sided p-value of 0.224. The 6- and 18-month intervals also include zero. These are exploratory comparisons using the fitted models and previously examined test period.

- [Actual exports, SARIMA forecasts, and signed errors](figure4_sarima_forecasts_and_errors.png)
- [Monthly error reduction from adding WSTS](figure5_wsts_monthly_improvement.png)
- [Annual comparisons](sarima_annual_improvement.csv) and [bootstrap results](sarima_bootstrap.csv)

## Robustness check

We keep the original forecasts and remove each model's five or ten largest absolute errors. The models may keep different months. The trimmed MAEs describe sensitivity to extreme errors. The full-sample MAE remains the main comparison because it uses the same 92 months for all models.

| Model | All 92 months | Own worst 5 removed | Own worst 10 removed |
| --- | ---: | ---: | ---: |
| Naive | 1,199.29 | 1,010.29 | 902.10 |
| Seasonal naive | 2,510.01 | 2,132.27 | 1,933.25 |
| Regression | 1,142.87 | 963.05 | 874.24 |
| Regression + WSTS | 1,478.84 | 1,332.31 | 1,222.58 |
| SARIMA | 832.00 | 686.07 | **599.97** |
| SARIMA + WSTS | **813.00** | **684.03** | 604.25 |
| ETS | 850.75 | 742.80 | 673.79 |
| ETS + constant | 849.61 | 741.98 | 673.07 |
| ETS + WSTS | 855.13 | 743.72 | 673.53 |

The two SARIMA models have the same five worst months. The WSTS model's lead shrinks to 2.04 after removing those months. Without each model's ten worst months, the SARIMA model without WSTS leads by 4.29.

![Monthly absolute errors for all nine models, with each model's five largest errors shown as solid dots and the next five shown as open dots](figure8_model_specific_high_error_months.png)

- [Trimmed MAE table](model_specific_trimmed_mae.csv) and [months removed by each model](model_specific_excluded_months.csv)
- [Additional check using the same high-error months for all models](model_error_sensitivity.csv) and [shared months removed](common_high_error_months.csv)

## Training diagnostics

The chosen seasonal ARIMA order is within one AICc point of the best nearby setting in both comparisons. Ljung–Box tests at lag 24 indicate remaining residual autocorrelation in both versions (both p < 0.001).

- [Training AICc](sarima_training_aicc.csv), [Ljung–Box results](sarima_residual_tests.csv), and [residual autocorrelation plots](figure6_sarima_residual_acf.png)

## Run the checks

From `Group8_Further_Analysis`, run `Rscript run_report_checks.R`. Install `forecast` and `knitr` first if needed. The script reruns the forecasts in [Further_Analysis.Rmd](../Further_Analysis.Rmd) using the existing monthly input and regenerates the tables and figures in this directory.
