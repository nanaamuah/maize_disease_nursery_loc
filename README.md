# Where to place a maize disease screening nursery in Ghana

Resistance screening only works when the disease appears reliably every season, hence, I used eight seasons of hourly weather to rank points across Ghana by how often the weather favours maize leaf diseases, and how steady that stress is from year to year. A short report is in `report.qmd` ([view the rendered report](https://nanaamuah.github.io/maize_disease_nursery_loc/report.html)).

## Data

- Hourly temperature and relative humidity, April to October 2017-2024, from the Open-Meteo historical weather API: https://open-meteo.com/en/docs/historical-weather-api
- Ghana region boundaries (ADM1) from geoBoundaries: https://www.geoboundaries.org

Both are downloaded by `01_get_weather.R`; nothing needs to be downloaded by hand.

## Folders

```
scripts/01_get_weather.R   builds a 0.5-degree grid of points and downloads the weather
scripts/02_pressure.R      counts risk days, finds hotspots, makes the map and plot
data/processed/            weather_hourly.rds, regions.rds (not in the repository)
outputs/                   site_pressure.csv, pressure_map.png, mean_vs_cv.png
```

## How to run

```r
renv::restore()
source("scripts/01_get_weather.R")
source("scripts/02_pressure.R")
```

## Weather rule

An hour counts as favourable when relative humidity is at least 90% and temperature is between 18 and 27 °C. A day with six or more such hours is a risk day. This follows the approach of Bhatia and Munkvold (2002) for gray leaf spot, who counted hours with relative humidity of at least 95% and temperatures of 22 to 30 °C; my thresholds are looser.

## Results

Mean risk days ranged from 82 to 214 per season across the 82 points and all 21 hotspots fell in the southern half of the country, mainly in the Western, Ashanti, Central and Eastern Regions. However, 17 points reached 205 days or more out of 214, so the rule is too loose to rank sites within the forest zone. Using the stricter thresholds of Bhatia and Munkvold (2002) would be the next step.

## AI use

I used Claude (Opus 5.5) to help write the README and report in a structured way, and Github Copilot to debug the scripts in Positron.

![Visitor Count](https://api.visitorbadge.io/api/visitors?path=nanaamuah/maize_disease_nursery_loc&countColor=%23263759)
