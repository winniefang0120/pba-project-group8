# Prepare the monthly Taiwan IC export and WSTS Asia Pacific data.
# Put the two source workbooks in data_raw/ before running this script.

library(readxl)

tw_file <- file.path("data_raw", "FSC3010R_Ra2.xlsx")
wsts_file <- file.path("data_raw", "WSTS-Historical-Billings-Report-Aug_2026.xlsx")
out_file <- file.path("data_clean", "monthly_data.csv")

if (!file.exists(tw_file) || !file.exists(wsts_file)) {
  stop("Place both source Excel files in the data_raw folder.")
}

tw_raw <- read_excel(tw_file, sheet = "Product_Country", col_names = FALSE)
wsts_raw <- read_excel(wsts_file, sheet = "Monthly Data", col_names = FALSE)

# Keep Taiwan's monthly CCC 8542 rows and the current-period export value.
labels <- trimws(as.character(tw_raw[[1]]))
monthly_rows <- which(grepl("^[0-9]{4}/[0-9]{4} \\([0-9]{2}\\)$", labels))
tw_dates <- as.Date(sub(
  "^[0-9]{4}/([0-9]{4}) \\(([0-9]{2})\\)$",
  "\\1-\\2-01", labels[monthly_rows]
))
tw_monthly <- data.frame(
  date = tw_dates,
  taiwan_export_musd = as.numeric(gsub(",", "", tw_raw[[3]][monthly_rows]))
)

# Read the WSTS Asia Pacific row and convert thousand US dollars to million US dollars.
year_now <- NA_integer_
apac_list <- list()
for (i in seq_len(nrow(wsts_raw))) {
  label <- trimws(as.character(wsts_raw[[1]][i]))
  if (!is.na(label) && grepl("^[0-9]{4}$", label)) {
    year_now <- as.integer(label)
  } else if (!is.na(label) && label == "Asia Pacific") {
    vals <- as.numeric(gsub(",", "", unlist(wsts_raw[i, 2:13], use.names = FALSE)))
    apac_list[[length(apac_list) + 1]] <- data.frame(
      date = as.Date(sprintf("%04d-%02d-01", year_now, 1:12)),
      wsts_apac_musd = vals / 1000
    )
  }
}
wsts_monthly <- do.call(rbind, apac_list)
wsts_monthly <- wsts_monthly[!is.na(wsts_monthly$wsts_apac_musd), ]

# Move each WSTS date forward by two months to align it with its forecast target month.
month_id <- as.integer(format(wsts_monthly$date, "%Y")) * 12L +
  as.integer(format(wsts_monthly$date, "%m")) - 1L + 2L
lag2_dates <- as.Date(sprintf("%04d-%02d-01", month_id %/% 12L, month_id %% 12L + 1L))
wsts_lag2 <- data.frame(date = lag2_dates, wsts_apac_lag2_musd = wsts_monthly$wsts_apac_musd)

project_data <- merge(tw_monthly, wsts_monthly, by = "date")
project_data <- merge(project_data, wsts_lag2, by = "date")
project_data <- project_data[order(project_data$date), ]
rownames(project_data) <- NULL

stopifnot(nrow(project_data) == 452L)
stopifnot(!anyNA(project_data[c("taiwan_export_musd", "wsts_apac_musd", "wsts_apac_lag2_musd")]))
write.csv(project_data, out_file, row.names = FALSE)
cat("Saved", nrow(project_data), "monthly rows to", out_file, "\n")
cat("Period:", format(min(project_data$date)), "to", format(max(project_data$date)), "\n")
