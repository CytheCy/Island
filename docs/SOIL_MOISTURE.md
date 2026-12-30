# Soil moisture

Moisture is a relative growing-condition proxy. No rainfall time series or weather state is saved. Rain starts at 0.19 plus 0.55 times island moisture. Add a signed elevation difference from 160 m west, clamped between −0.12 and +0.08, low-frequency noise with coefficient 0.21, and a small valley bonus. The result is clamped to 0.07–0.96. This approximates westerly exposure and leeward shelter without tracking air masses.

Combine 74% of rain with up to 0.24 from contributing area, 0.25 from freshwater within 64 m and 0.08 from gentle ground. Subtract up to 0.12 for rock. Clamp and quantize to a byte. Surface soil and exposed rock also influence channel initiation. Thin permeable cover and evaporation are represented only through supply and relative dryness.

Agricultural moisture favors moderate conditions and penalizes flood risk. The query retains the v2 slope, lowland, soil and setback factors. Settlement scores also avoid stream corridors. The [survey](hydrology/survey.csv) uses connected footprints, documented in the [report](STAGE_03C_REPORT.md). Dry pasture and orchard candidates remain possible. Neither slope masks nor a single support probe certifies access or suitability for planting.
