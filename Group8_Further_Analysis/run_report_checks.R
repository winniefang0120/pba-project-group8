# From this directory, run: Rscript run_report_checks.R
# The original R Markdown is the source of the one-month-ahead forecasts.
run_report_checks <- function() {
  if (!file.exists("Further_Analysis.Rmd") || !file.exists("monthly_data.csv")) {
    stop("Run this script from the Group8_Further_Analysis directory.")
  }
  extracted <- tempfile(fileext = ".R")
  on.exit(unlink(extracted), add = TRUE)
  knitr::purl("Further_Analysis.Rmd", output = extracted, documentation = 0, quiet = TRUE)
  analysis <- new.env()
  source(extracted, local = analysis)

  previous <- setwd("report_checks")
  on.exit(setwd(previous), add = TRUE)
  source("table5_test_diagnostics.R", local = analysis)
  source("submission_inference.R", local = analysis)
  source("report_diagnostics.R", local = analysis)
  source("forecast_error_sensitivity.R", local = analysis)
  source("forecast_error_model_trim.R", local = analysis)
}
run_report_checks()
