# NDVI and the Area Yield Index: A Basis Risk Check for Georgia Cotton

## Related work

This project is part of a broader set of materials exploring index insurance and remote sensing, 
alongside the [rainfall-vegetation-comovement](https://github.com/shikshit04/rainfall-vegetation-comovement) 
repo and an [ArcGIS StoryMap](https://arcg.is/0vnzHL0) covering the same basis-risk concept visually with 
satellite imagery and GIS tools.

## Background: how row-crop area insurance actually works

There are different types of federal insurance products based on crop types.
Georgia is home to large row-crop growers. Accordingly, the insurance 
product that fits the cotton growers in Georgia are STAX, and ARPI, 
discussed below. These are different from Rainfall index and Vegetation
indexed insurance products that focuses on the pasture and forage based farms:

- **STAX (Stacked Income Protection Plan):** It is cotton-specific area
  revenue insurance product. Payouts are made whenever **county-average
  revenue** fall below a threshold number. Its payouts are not based on
  individual farm's actual results.
- **Area Risk Protection Insurance (ARPI):** provides coverage based
  on the experience of an entire area (generally a county), for
  yield or revenue. As RMA's own documentation states, individual
  farm yields or revenues are not considered, so it's possible for a
  farm to experience a real loss and not receive a payout under ARPI.

## Research question

**Does satellite-measured vegetation health (NDVI) predict a county's
Area Yield Index?**

A strong relationship would suggest that NDVI could be helpful in supplementing
or even improving area-yield insurance products for cotton. A weak relationship
would, however, suggest that the vegetation greenness alone is not a reliable 
measure for the yield outcomes round which these products are built.

## Data sources (all real)

| Variable | Source | Description |
|---|---|---|
| NDVI | Sentinel-2 Surface Reflectance (`COPERNICUS/S2_SR_HARMONIZED`), via Google Earth Engine | cloud-masked, growing-season (Apr-Sep) median composite NDVI |
| Cotton yield | USDA NASS Quick Stats (`COTTON, UPLAND - YIELD, MEASURED IN LB / ACRE`), county-level annual survey data | Official yield estimates for the same 12 counties, 2019-2024 |

**County selection:** Using 2023 cotton acreage data from NASS, USDA following 
12 Georgia counties selected for this anlaysis. They were top 12 counties based 
on cotton acreage ranking. Counties are: Dooly, Colquitt, Worth, Mitchell, Bulloch, 
Crisp, Brooks, Wilcox, Coffee, Irwin, Turner, Berrien.

**Time period:** Raw data spans 2019-2024 (72 county-year observations). However, 
while computing Area Yield Index (AYI) based on traling average technique, the 
observations from year 2019 was dropped. Thus, the regression was run on the **60
county-year observations across 12 counties and 5 years (2020-2024)**. 

## Model specification

```
AYI_it = alpha_i + gamma_t + beta * NDVI_it + epsilon_it
```

Where, the AYI is Area Yield Index. It is constructed the same way STAX/ARPI
construct their area yield measure:

```
AYI_it = (Yield_it / Expected_Yield_it) * 100
```

**Expected_Yield_it is a trailing average**, using only years before the current one 
for that county, not a full-sample average. This matters because STAX and ARPI both 
set a county's expected yield before the crop year, using historical data only. 

- **alpha_i** — county fixed effects: It absorbs each county's baseline yield level 
  due to time-invariant factors of each county like soil quality, typical management 
  practices and so on. 
- **gamma_t** — year fixed effects: It absorbs statewide shocks common to all counties 
  in a given year (drought, hurricanes, price-driven input decisions)
- **beta** — the coefficient of interest: the within-county relationship between 
  satellite-measured vegetation health and the area yield index
- **epsilon_it** — error term; standard errors clustered by county

## Estimation 

**Fixed-effects panel design**. NDVI and yield are both outcomes of the
same underlying growing-season conditions, so this model measures how
closely does vegetation greenness (as measured by satellite imagery) reflect 
realized yield of a crop (in this case Cotton), after accounting for each county's
own baseline and each year's statewide conditions.

## Results

Estimated on the corrected panel (12 counties, 5 years, n = 60):
 
| | Estimate |
|---|---|
| NDVI coefficient (beta) | 292.596 |
| Standard error (clustered by county) | 111.459 |
| p-value | 0.0236 |
| Overall R-squared | 0.540 |
| Within R-squared | 0.239 |
 
**Interpretation:** a 0.1 increase in growing-season NDVI is associated with roughly 
a 29-point increase in the Area Yield Index (where 100 is a county's own average year), 
holding county and year effects fixed. This is **significant at the 5 percent level** 
(p = 0.0236). The overall R-squared (0.540) is driven substantially by the county and 
year fixed effects; the **within R-squared (0.239)** is the more honest number for 
NDVI's own contribution, meaning NDVI explains about 24 percent of the year-to-year 
variation in a county's yield index, after removing each county's baseline level and 
each year's statewide shock.

## Robustness checks
 
Two checks were performed to deem this result reliable and robustness.
 
**Alternate standard errors.** Since 12 cluster were small number in this kind of inference 
exercises, it was important to run a robustness check. Re-running the regression with 
heteroskedasticity-robust (HC1) standard errors instead of clustering by county produced a 
*smaller* standard error (98.80) and a *stronger* significance level (p < 0.01) than the clustered 
version. Agreement between two different assumptions about the error structure is a reasonable 
sign the result isn't an outcome of the clustering choice specifically.
 
**Sensitivity to an extreme observation** One observation, Crisp County in 2022, stood out visually as 
an outlier: its actual Area Yield Index came in about 23 points below what the model predicted, by far
the largest gap in the panel. Re-running the regression with that single county-year excluded (n = 59)
produced a coefficient of 234.1 (down from 292.6) and a within R-squared of 0.200 (down from 0.239),
but the result remained significant at the 5 percent level (p = 0.024). Crisp 2022 was an influential
point, contributing meaningfully to the estimated coefficient, but the relationship did not depend
entirely on it.


## What the biggest gaps actually look like
 
Two county-years show basis risk running in opposite directions, using STAX's actual payout structure 
(coverage typically starts at 90 percent of expected yield and maxes out at 70 percent):
 
**Crisp County, 2022.** The NDVI-based model predicted an Area Yield Index around 93.9, close to a 
normal year and above where STAX would even start paying. The actual index came in at 70.7, right at 
the edge of STAX's maximum payout. Anyone reading the satellite signal alone would have badly 
underestimated how bad this year got, at least by the measure that decides payment.
 
**Bulloch County, 2024.** The model predicted an index around 83.2, a year bad enough to likely trigger 
some payout. The actual index was 97.7, well above the 90 percent trigger. No payout would have been due, 
despite what the satellite data implied.

So in this dataset, basis risk cuts both ways. NDVI tracks real outcomes closely enough that the regression 
comes out significant, but it still isn't a substitude for the area yield index itself, and in individual  
cases the disagreement between the two is large enough to actually matter to a policyholder.
 
## Consistency with prior literature
 
This result sits within the range reported in existing research, once compared carefully. Nguyen,
Mushtaq, Kath, Nguyen-Huy, and Reymondin (2025), in a systematic review of satellite-based data for
agricultural index insurance, report satellite-derived vegetation productivity measures correlating
with outcomes in roughly the 43.8-62% range across the studies they reviewed. Converting that
correlation range to an R-squared basis (squaring each figure, since the review reports correlations
rather than R-squared directly) gives a rough comparison band of about 0.19-0.38. This project's
within R-squared of 0.239 falls inside that range, consistent with a real, if moderate, relationship
rather than an unusually weak or strong one.
 
Turvey and McLaurin (2012), testing NDVI against yields, precipitation, and extreme heat across 60
U.S. locations from 1982 to 2003, similarly found the NDVI-yield relationship to be real but highly
variable depending on location-specific characteristics. That's consistent with this analysis using a
single pooled slope across 12 different counties, when the true relationship likely varies somewhat
county to county. Testing that directly, using an interaction specification the way the companion repo
does, would be a natural next step.
 
Full regression output: [`model2_coefficients.csv`](model2_coefficients.csv). The full county-year
comparison behind the basis-risk examples above is in
[`model2_disagreement_table.csv`](model2_disagreement_table.csv).
 
## Repo structure
 
```
.
├── data/
│   ├── ndvi_precip_panel.csv        # Same Sentinel-2 NDVI data as the companion repo
│   └── nass_cotton_yield.csv        # Real NASS Quick Stats cotton yield, 2019-2024
├── src/
│   ├── data_prep.R                  # Merges NDVI + yield, builds the trailing-average Area Yield Index
│   └── regression_model.R           # Two-way FE regression, clustered SE, HC1 check, leave-one-out check
├── outputs/
│   ├── model2_coefficients.csv      # Regression coefficient, SE, t-statistic, p-value
│   ├── model2_disagreement_table.csv # Every county-year, sorted by gap between actual and predicted AYI
│   ├── ndvi_ayi_scatter_raw.png     # NDVI vs. AYI, pooled, before removing county/year averages
│   └── ndvi_ayi_scatter_within.png  # NDVI vs. AYI, within county-year (matches what the regression tests)
├── earth_engine_script.js           # Same GEE NDVI script as the companion repo
├── install.R
└── LICENSE
```
 
## Running it
 
```r
Rscript install.R
cd src
Rscript regression_model.R
mv *.csv *.png ../outputs/
```
 
## Limitations
 
This is an exploratory check, not a calibrated insurance product or a claim that NDVI should replace
an area yield index. Twelve counties is a small number of clusters for cluster-robust inference, which
is why the result was checked against an alternate standard error method above. One observation, Crisp
County 2022, has an outsized influence on the coefficient, which is why the result was also checked
with it excluded. Both checks held up, but a larger historical dataset and more counties would be needed
before treating this as more than a suggestive result.
 
## License
 
MIT — see [LICENSE](LICENSE).