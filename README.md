
## Related work

This project is part of a broader set of materials exploring index insurance and remote sensing, 
alongside the [rainfall-vegetation-comovement](https://github.com/shikshit04/rainfall-vegetation-comovement) 
repo and an [ArcGIS StoryMap](https://arcg.is/0Xjn5W3) covering the same basis-risk concept visually with 
satellite imagery and GIS tools.

## Background: how row-crop area insurance actually works

There are different types of insurance products based on commodity types.
Georgia is home to large row-crop growers. Accordingly, the insurance 
product that fits the cotton growers in Georgia are STAX, and ARPI, 
discussed below. These are different from Rainfall index and Vegetation
indexed insurance products focusing on the pasture and forage based farms:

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

A strong relationship would suggest that NDVI could helpful in supplementing
or even improving area-yield insurance products for cotton. A weak relationship
would, however, suggest that the vegetation greenness alone is not a reliable 
measure for the yield outcomes round which these products are built.

## Data sources (all real)

| Variable | Source | Description |
|---|---|---|
| NDVI | Sentinel-2 Surface Reflectance (`COPERNICUS/S2_SR_HARMONIZED`), via Google Earth Engine | cloud-masked, growing-season (Apr-Sep) median composite NDVI |
| Cotton yield | USDA NASS Quick Stats (`COTTON, UPLAND - YIELD, MEASURED IN LB / ACRE`), county-level annual survey data | Official yield estimates for the same 12 counties, 2019-2024 |

**County selection:** the 12 Georgia counties selected by 2023 NASS 
cotton acreage ranking (Dooly, Colquitt, Worth, Mitchell, Bulloch, 
Crisp, Brooks, Wilcox, Coffee, Irwin, Turner, Berrien).

**Time period:** 2019-2024 (72 county-year observations) 

## Model specification

```
AYI_it = alpha_i + gamma_t + beta * NDVI_it + epsilon_it
```

Where, the AYI is Area Yield Index. It is constructed the same way STAX/ARPI
construct their area yield measure:

```
AYI_it = (Yield_it / mean(Yield_i)) * 100
```

- **alpha_i** — county fixed effects: It absorbs each county's baseline 
  yield level due to time-invariant factors of each county like soil 
  quality, typical management practices and so on. 
- **gamma_t** — year fixed effects: It absorbs statewide shocks common to
  all counties in a given year (drought, hurricanes, price-driven
  input decisions)
- **beta** — the coefficient of interest: the within-county
  relationship between satellite-measured vegetation health and the
  area yield index
- **epsilon_it** — error term; standard errors clustered by county

## Estimation 

**Fixed-effects panel design**. NDVI and yield are both outcomes of the
same underlying growing-season conditions, so this model measures how
closely does vegetation greenness (as measured by satellite imagery) reflect 
realized yield of a crop (in this case Cotton).

## Results

Estimated on the real panel (12 counties x 6 years, 2019-2024, n=72):

| | Estimate |
|---|---|
| NDVI coefficient (beta) | 190.885 |
| p-value | 0.0549 |
| Overall R-squared | 0.440 |
| Within R-squared | 0.118 |

**Interpretation:** a 0.1 increase in growing-season NDVI is
associated with roughly a 19-point increase in the Area Yield Index
(where 100 = a county's own average year). This is **marginally
significant** — just above the conventional 5% threshold (p = 0.055),
meaning it would be considered significant at the 10% level. This marginal
significance is more suggestive that there is some plausible real relationship 
between AYI and NDVI.

The overall R-squared (0.440) is substantially driven by the county 
and year fixed effects. The **within R-squared (0.118)** is relatively 
more honest number: NDVI alone explains about 12% of  the annual 
variation in a county's yield index, after removing each county's 
baseline level and each year's statewide shock. 


## Consistency with prior literature

This result sits squarely within the range reported in existing
research. The systematic review by Adjabui et al. (2025) found
satellite vegetation indices typically correlate with yield losses in
the 44-62% range, reaching the often-cited ~90% figure only in the
best-performing individual cases. This project's within R-squared of
0.118 (i.e., NDVI explaining about 12% of within-county yield
variation) is on the lower end of that spectrum but consistent with
it being a real, if modest, relationship rather than an outlier.
Ballagh et al. (2012), testing NDVI against yields across 60 U.S.
locations, similarly found the NDVI-yield relationship to be real but
highly variable depending on location-specific characteristics —
consistent with this analysis using a single pooled slope across 12
different counties, when the true relationship likely varies somewhat
county to county (a natural extension using the interaction
specification, as in the companion repo, would test this directly).

Full regression output: [`outputs/regression_summary.txt`](outputs/regression_summary.txt).

## Repo structure

```
.
├── data/
│   ├── ndvi_precip_panel.csv       # Same Sentinel-2 NDVI data as the companion repo
│   └── nass_cotton_yield.csv        # Real NASS Quick Stats cotton yield, 2019-2024
├── src/
│   ├── data_prep.R                  # Merges NDVI + yield, builds Area Yield Index
│   └── regression_model.R           # Two-way FE regression, clustered SE (fixest)
├── outputs/
│   └── regression_summary.txt       # Full regression output + R-squared
├── earth_engine_script.js           # Same GEE NDVI script as the companion repo
├── install.R
└── LICENSE
```

## Running it

```r
Rscript install.R
cd src
Rscript regression_model.R
```

## License

MIT — see [LICENSE](LICENSE).
