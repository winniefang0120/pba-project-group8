# Make the two figures for the data first-look PDF.
library(ggplot2)
library(scales)

data <- read.csv(file.path("data_clean", "monthly_data.csv"), stringsAsFactors = FALSE)
data$date <- as.Date(data$date)

long_data <- rbind(
  data.frame(date = data$date, series = "Taiwan IC exports", value = data$taiwan_export_musd),
  data.frame(date = data$date, series = "WSTS Asia Pacific billings", value = data$wsts_apac_musd)
)

fig1 <- ggplot(long_data, aes(x = date, y = value)) +
  geom_line(color = "#2C6284", linewidth = 0.45) +
  facet_wrap(~series, ncol = 1, scales = "free_y") +
  scale_x_date(breaks = as.Date(paste0(seq(1990, 2025, 5), "-01-01")), date_labels = "%Y", expand = expansion(mult = c(0.01, 0.02))) +
  scale_y_continuous(labels = label_comma()) +
  labs(x = NULL, y = "US$ million") +
  theme_minimal(base_size = 12) +
  theme(
    strip.text = element_text(face = "bold", color = "#244B67", hjust = 0),
    strip.background = element_blank(),
    panel.grid.minor = element_blank(),
    axis.text = element_text(color = "#39464F"),
    panel.spacing = unit(1.1, "lines")
  )
ggsave(file.path("figures", "figure1_monthly_series.png"), fig1, width = 9, height = 6.6, dpi = 300, bg = "white")

data$year <- as.integer(format(data$date, "%Y"))
data$period <- cut(data$year, breaks = c(1988, 2000, 2010, 2020, 2026),
                   labels = c("1989-2000", "2001-2010", "2011-2020", "2021-2026"))

fig2 <- ggplot(data, aes(x = wsts_apac_lag2_musd, y = taiwan_export_musd, color = period)) +
  geom_point(alpha = 0.58, size = 1.5) +
  scale_x_log10(labels = label_comma()) +
  scale_y_log10(labels = label_comma()) +
  scale_color_brewer(palette = "Dark2", name = "Year") +
  labs(subtitle = "Each point is one month; WSTS billings are from two months earlier",
       x = "WSTS Asia Pacific billings, t-2 (US$ million)",
       y = "Taiwan IC exports, t (US$ million)") +
  theme_minimal(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold", color = "#244B67", size = 14),
    plot.subtitle = element_text(color = "#596875"),
    panel.grid.minor = element_blank(),
    axis.text = element_text(color = "#39464F"),
    legend.position = "bottom"
  )
ggsave(file.path("figures", "figure2_lagged_scatter.png"), fig2, width = 9, height = 5.8, dpi = 300, bg = "white")
