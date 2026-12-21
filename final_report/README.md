# Final report

- [Submitted final report](Group8_Final_Report_Submitted.pdf).
- [Gordon's statistical analysis](gordon_statistical_analysis/Statistical_Analysis_CI95.pdf) and its [R Markdown source](gordon_statistical_analysis/Statistical_Analysis_CI95.Rmd).
- [Accuracy estimates](gordon_statistical_analysis/model_mae_ci95.csv), [paired forecast tests](gordon_statistical_analysis/paired_diff_dm_ci95.csv), [prediction interval coverage](gordon_statistical_analysis/prediction_interval_95.csv), and [annual results](gordon_statistical_analysis/yearly_breakdown_ci95.csv).
- [MAE confidence interval figure](gordon_statistical_analysis/fig1_mae_ci95.png) and [paired MAE difference figure](gordon_statistical_analysis/fig2_wsts_delta_mae_ci95.png).
- [Additional reproducible report checks](../Group8_Further_Analysis/report_checks/) including the sensitivity analysis reported in the paper.

## Running Gordon's analysis

Open `gordon_statistical_analysis/Statistical_Analysis_CI95.Rmd` in RStudio and click **Knit**. The matching `monthly_data.csv` is in the same folder. Install `forecast`, `sandwich`, `lmtest`, `boot`, `ggplot2`, `knitr`, `kableExtra`, and `rmarkdown` and have XeLaTeX and its LaTeX table packages installed (including multirow, wrapfig, colortbl, pdflscape, xltabular, threeparttable, threeparttablex, ulem and makecell). The R Markdown contains a fixed seed.

The input CSV matches the existing project monthly data. Original WSTS workbooks are not included here. For data sources and preparation, see the [data package](../Milestone3_Team_Package/README.md).

## Reading the results

The original analysis uses `NeweyWest(..., prewhite = FALSE)` with automatic bandwidth and t critical values. The later [report checks](../Group8_Further_Analysis/report_checks/) use a fixed six-month HAC lag and normal critical values; their confidence intervals need not be identical.

The submitted report's Table 7 reports both an absolute-error DM test (p = 0.136) and a squared-error DM test (p = 0.041). The conclusion should be read specifically as the improvement in **MAE** not reaching the 5% significance threshold. A test based on squared errors gives p = 0.387 after excluding January–August 2026.

Table 11's 95.0%–100.0% interval for ETS coverage comes from R's default continuity-corrected `prop.test(92, 92)`. Using `correct = FALSE` instead gives 96.0%–100.0%. The observed coverage in the test period is 92 of 92 months under either convention.

Table 5 in the submitted report is reproducible from [the test-period diagnostics code](../Group8_Further_Analysis/report_checks/table5_test_diagnostics.R) and [its results](../Group8_Further_Analysis/report_checks/table5_test_diagnostics.csv). Run the full checks as described in the [checks README](../Group8_Further_Analysis/report_checks/README.md).
