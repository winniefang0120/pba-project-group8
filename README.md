# PBA Group 8: Taiwan IC Export Forecasts

**Team:** Winnie Fang, Edbert Louise, Gordon Li

We study whether WSTS（World Semiconductor Trade Statistics) Asia Pacific semiconductor sales help predict Taiwan's monthly integrated circuit exports (CCC 8542).

## Find our work

- [Final report and Gordon's statistical analysis](final_report/): submitted report, original R Markdown, statistical tables, and figures.

- [Milestone 1](milestone1/): project setup.
- [Milestone 2](milestone2/): [research proposal](milestone2/Milestone2_Research_Proposal_EN.pdf) and initial data preparation.
- [Milestone 3](Milestone3_Team_Package/): [figures and write-up](Milestone3_Team_Package/上傳的檔案final%20upload%20file/Milestone3_Initial_Analysis.pdf), [R Markdown](Milestone3_Team_Package/上傳的檔案final%20upload%20file/Milestone3_Initial_Analysis.Rmd), [figure code](Milestone3_Team_Package/scripts/make_figures.R).
- [Milestone 4](milestone4/): [forecast results PDF](milestone4/Milestone4_Forecast_Results.pdf), [R Markdown](milestone4/Milestone4_Forecast_Results.Rmd), [analysis script](milestone4/forecast_analysis.R).
- [Further analysis](Group8_Further_Analysis/): exploratory ETS and seasonal ARIMA comparisons, including WSTS adjustments; [PDF](Group8_Further_Analysis/Further_Analysis.pdf), [R Markdown](Group8_Further_Analysis/Further_Analysis.Rmd), and [data](Group8_Further_Analysis/monthly_data.csv).
- [Final report forecast checks](Group8_Further_Analysis/report_checks/): paired forecast errors, block bootstrap, SARIMA diagnostics, and comparisons after removing each model's largest errors.
- [Clean data](Milestone3_Team_Package/data_clean/monthly_data.csv) and [codebook](Milestone3_Team_Package/data_clean/codebook.csv).

## Reproduce the results

Download or clone this repository, open RStudio, and set the working directory to the repository root. Install the packages `rmarkdown`, `knitr`, `ggplot2`, `scales` and `forecast` if needed. A LaTeX installation with XeLaTeX is needed to knit the PDFs.

Run the Milestone 4 analysis from the repository root:

```r
source("milestone4/forecast_analysis.R")
```

To produce the report in RStudio, open `milestone4/Milestone4_Forecast_Results.Rmd` and click **Knit**. For Milestone 3, open its R Markdown linked above and click **Knit**. To regenerate the figures separately, set the working directory to `Milestone3_Team_Package` and run `source("scripts/make_figures.R")`.

For the further analysis, open `Group8_Further_Analysis/Further_Analysis.Rmd` in RStudio and click **Knit**. Keep `monthly_data.csv` in the same folder as the R Markdown file. The analysis is exploratory and assumes the needed earlier data are available at forecast time.

Data preparation from the original Excel files is explained in [the data package README](Milestone3_Team_Package/README.md). Check WSTS terms before sharing raw or derived data. Removing a file from the current repository does not remove copies already present in Git history.
