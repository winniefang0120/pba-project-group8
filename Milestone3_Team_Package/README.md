# Team data handoff

This folder contains the cleaned monthly data, the scripts used to prepare and plot it, and a codebook.

## Files
- `data_clean/monthly_data.csv`: 452 matched monthly rows, January 1989 to August 2026.
- `scripts/prepare_data.R`: reads the two source workbooks, extracts the needed monthly series, converts WSTS from thousand to million US dollars, joins by month, and writes the clean CSV.
- `scripts/make_figures.R`: creates the two first-look figures from the clean CSV.
- `data_clean/codebook.csv`: variable names, meanings, units, and sources.

## To refresh the data and figures
1. Put `FSC3010R_Ra2.xlsx` and `WSTS-Historical-Billings-Report-Aug_2026.xlsx` in `data_raw/`.
2. From this folder, run `Rscript scripts/prepare_data.R`.
3. Run `Rscript scripts/make_figures.R`.

The scripts need the R packages `readxl`, `ggplot2`, and `scales`.

## Sources and sharing
Taiwan trade data: International Trade Administration query, source data from Customs Administration. The Taiwan rows use CCC 8542 and the report's current-period monthly values. https://publicinfo.trade.gov.tw/cuswebo/FSCE000F/FSCE000F?menuURL=FSCE000F
WSTS data: Historical Billings Report, Asia Pacific monthly series. Values are converted from thousand to million US dollars. https://www.wsts.org/67/Historical-Billings-Report

The source Excel workbooks are not included. The WSTS report is copyrighted. Check the course repository and WSTS sharing terms before putting WSTS-derived data in a public repository. This ZIP is for the team handoff; it does not push anything to GitHub.
