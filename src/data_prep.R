# data_prep.R
# Goal: combine two real datasets - satellite NDVI and NASS cotton
# yield (lb per acre) - into one table, and build the Area Yield
# Index (AYI) useful in regression later.

# The Area Yield Index formula (mirrors how STAX and Area Risk
# Protection Insurance define an area yield index):
#   AYI = (this year's county yield / that county's expected
#          yield, based on prior years only) * 100

# A value of 100 means "an average year for that county." Below 100
# means a worse-than-usual year; above 100 means better-than-usual.

# NOTE: the expected yield is now a trailing average.
# STAX and ARPI expected yields are set before the crop year using
# historical data only, so a county's 2022 expected yield can only
# include results from previous years.

# ---- Load both datasets ----
ndvi_data <- read.csv("../data/ndvi_precip_panel.csv")
yield_data <- read.csv("../data/nass_cotton_yield.csv")

# Rename
names(ndvi_data)[names(ndvi_data) == "NAME"] <- "county"

# ---- Merge the two tables together ----
panel <- merge(ndvi_data, yield_data, by = c("county", "year"))

# ---- Check that the merge actually worked as expected ----
# merge() silently drops any county-year that doesn't match exactly between the two files. 

cat("Rows after merge:", nrow(panel), "\n")
cat("Counties in NDVI data but missing from yield data:",
    setdiff(unique(ndvi_data$county), unique(yield_data$county)), "\n")
cat("Counties in yield data but missing from NDVI data:",
    setdiff(unique(yield_data$county), unique(ndvi_data$county)), "\n")

# ---- Sort by county, then year ----
# The trailing-average step below depends on each county's rows being in year order. 
panel <- panel[order(panel$county, panel$year), ]

# ---- Calculate each county's trailing average yield ----

panel$trailing_avg_yield <- ave(
  panel$yield_lb_per_acre, panel$county,
  FUN = function(x) c(NA, cumsum(x[-length(x)]) / seq_along(x[-length(x)]))
)

# ---- Build the Area Yield Index ----
panel$area_yield_index <- (panel$yield_lb_per_acre / panel$trailing_avg_yield) * 100

# ---- Drop the first-year rows that have no trailing average ----

panel <- panel[!is.na(panel$area_yield_index), ]

# ---- Confirm final panel size ----
cat("Final panel rows (after dropping first-year-per-county):", nrow(panel), "\n")
cat("Counties in final panel:", length(unique(panel$county)), "\n")
cat("Years per county range:",
    min(table(panel$county)), "-", max(table(panel$county)), "\n")