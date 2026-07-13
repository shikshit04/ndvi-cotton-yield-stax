# regression_model.R

# Goal: test whether satellite-measured vegetation health (NDVI)
# predicts the Area Yield Index (AYI) - the same kind of area-level
# yield outcome that USDA's STAX and Area Risk Protection Insurance
# (ARPI) programs actually use to trigger payouts for cotton growers.

# This is the row-crop-relevant companion to the other repo in this
# pair, which tested NDVI against a Rainfall Index for pasture/
# rangeland insurance instead.

# The model, in plain words:

#   AYI = (a number for each county) + (a number for each year)
#         + (a slope) * (NDVI) + (leftover error)

# fixed-effects 
# - county fixed effect: soaks up each county's normal baseline yield
# - year fixed effect: soaks up statewide shocks common to all
#   counties in a given year (drought, hurricanes, price swings)
# - the slope is the number we care about: does a county's yield
#   index move with its satellite-measured vegetation health, after
#   removing those two other effects?

# ---- Load the fixest package ----
library(fixest)

# ---- Run data_prep.R to build the merged panel ----
source("data_prep.R")

# ---- Run the regression ----
model_result <- feols(
  area_yield_index ~ NDVI | county + year,
  data = panel,
  cluster = ~county
)

# ---- Print the full results table ----
summary(model_result)

# ---- Get R-squared ----
# r2() is a fixest function that returns several types of R-squared.
# "r2" is the standard overall R-squared.
# "wr2" is the "within R-squared" - how much of the variation NDVI

r2(model_result, c("r2", "wr2"))

# ---- Pull out just the number we care about ----
beta <- coef(model_result)["NDVI"]
p_value <- pvalue(model_result)["NDVI"]

cat("\nNDVI coefficient (beta):", round(beta, 3), "\n")
cat("p-value:", round(p_value, 4), "\n")

if (p_value < 0.05) {
  cat("=> Statistically significant relationship at the 5% level.\n")
} else {
  cat("=> Not statistically significant at the 5% level.\n")
}
