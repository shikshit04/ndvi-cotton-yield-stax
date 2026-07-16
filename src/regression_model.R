# regression_model.R

# Goal: test whether satellite-measured vegetation health (NDVI)
# predicts the Area Yield Index (AYI) - the same kind of area-level
# yield outcome that USDA's STAX and Area Risk Protection Insurance
# (ARPI) programs actually use to trigger payouts for cotton growers.

# This is the row-crop-relevant companion to the other repo in this
# pair, which tested NDVI against a Rainfall Index for pasture/
# rangeland insurance instead.

# The model:

# AYI_it = alpha_i + gamma_t + beta * NDVI_it + epsilon_it
# where,
#   alpha_i = county fixed effects (absorb time-invariant differences:
#             soil quality, typical crop mix, baseline yield potential)
#   gamma_t = year fixed effects (absorb statewide shocks common to all
#             counties in a given year: regional drought, hurricanes,
#             price-driven acreage shifts)
#   beta    = coefficient of interest: the within-county relationship
#             between satellite-measured vegetation health and the
#             area yield index used to trigger STAX/ARPI payouts

library(fixest)

source("data_prep.R")

# ---- Regression analysis ----

model_result <- feols(
  area_yield_index ~ NDVI | county + year,
  data = panel,
  cluster = ~county
)

# ---- results table ----

summary(model_result)

# ---- R-squared ----
# r2() is a fixest function that returns several types of R-squared.
# "r2" is the standard overall R-squared.
# "wr2" is the "within R-squared" - how much of the variation NDVI

r2(model_result, c("r2", "wr2"))

# ---- Extarct beta coeff. and p value  ----

beta <- coef(model_result)["NDVI"]
p_value <- pvalue(model_result)["NDVI"]
cat("\nNDVI coefficient (beta):", round(beta, 3), "\n")
cat("p-value:", round(p_value, 4), "\n")

if (p_value < 0.05) {
  cat("=> Statistically significant at the 5% level.\n")
} else if (p_value < 0.10) {
  cat("=> Statistically significant at the 10% level (not at 5%).\n")
} else {
  cat("=> Not statistically significant at conventional levels.\n")
}

# ---- Compare clustered SEs against a different SE method ----

model_hc1 <- feols(
  area_yield_index ~ NDVI | county + year,
  data = panel,
  vcov = "HC1"
)
etable(model_result, model_hc1, headers = c("Clustered (county)", "HC1"))

# ---- Finding the county-years where NDVI and AYI disagree the most ----

panel$AYI_predicted <- predict(model_result)
panel$AYI_residual <- panel$area_yield_index - panel$AYI_predicted
disagreement_table <- panel[order(panel$AYI_residual),
                            c("county", "year", "NDVI", "area_yield_index", "AYI_predicted", "AYI_residual")]
print(disagreement_table)

# ---- Plot 1: raw pooled scatter ----

library(ggplot2)
ggplot(panel, aes(x = NDVI, y = area_yield_index)) +
  geom_point(aes(color = county), size = 3) +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  labs(title = "NDVI vs. Area Yield Index (raw, pooled)", x = "NDVI", y = "Area Yield Index") +
  theme_minimal()
ggsave("../outputs/ndvi_ayi_scatter_raw.png", width = 7, height = 5)

# ---- Plot 2: within county-year scatter ----

panel$NDVI_within <- resid(feols(NDVI ~ 1 | county + year, data = panel)) + mean(panel$NDVI)
panel$AYI_within <- resid(feols(area_yield_index ~ 1 | county + year, data = panel)) + mean(panel$area_yield_index)

ggplot(panel, aes(x = NDVI_within, y = AYI_within)) +
  geom_point(aes(color = county), size = 3) +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  labs(title = "NDVI vs. Area Yield Index (within county-year)", x = "NDVI (demeaned)", y = "Area Yield Index (demeaned)") +
  theme_minimal()
ggsave("../outputs/ndvi_ayi_scatter_within.png", width = 7, height = 5)

# Upon inspect of the two graphs: Crisp, 2022 looks oddly extreme 
# and might be single-highhandedly drawing our regression significance.
#Thus double-checking the regression without Crisp, 2022 observation
panel_no_crisp2022 <- panel[!(panel$county == "Crisp" & panel$year == 2022), ]

model_robust <- feols(
  area_yield_index ~ NDVI | county + year,
  data = panel_no_crisp2022,
  cluster = ~county
)
summary(model_robust)

# ---- Exporting to excel csv ----

tidy_out <- broom::tidy(model_result)
write.csv(tidy_out, "../outputs/model2_coefficients.csv", row.names = FALSE)

# ---- Exporting the disagreement table to a file too ----

write.csv(disagreement_table, "../outputs/model2_disagreement_table.csv", row.names = FALSE)

