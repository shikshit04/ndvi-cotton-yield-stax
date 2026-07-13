# data_prep.R

# Goal: combine two real datasets - satellite NDVI and NASS cotton 
# yield (lb per acre) - into one table, and build the Area Yield 
# Index (AYI) used in the regression.

# The Area Yield Index formula (mirrors how STAX and Area Risk
# Protection Insurance define an area yield index):

#   AYI = (this year's county yield / that county's own average
#          yield) * 100

# A value of 100 means "an average year for that county." Below 100
# means a worse-than-usual year; above 100 means better-than-usual.

# ---- Load both datasets ----
ndvi_data <- read.csv("../data/ndvi_precip_panel.csv")
yield_data <- read.csv("../data/nass_cotton_yield.csv")

# Rename
names(ndvi_data)[names(ndvi_data) == "NAME"] <- "county"

# ---- Merge the two tables together ----
panel <- merge(ndvi_data, yield_data, by = c("county", "year"))

# ---- Calculate each county's own average yield ----
county_average_yield <- ave(panel$yield_lb_per_acre, panel$county)

# ---- Build the Area Yield Index ----
panel$area_yield_index <- (panel$yield_lb_per_acre / county_average_yield) * 100

# ---- Look at the result ----
head(panel, 10)

cat("\nNumber of rows:", nrow(panel), "\n")
cat("Number of counties:", length(unique(panel$county)), "\n")
cat("Number of years:", length(unique(panel$year)), "\n")
