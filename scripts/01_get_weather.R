# This script downloads hourly temperature and humidity for points across Ghana
library(sf)
library(dplyr)
library(purrr)
library(tidyr)
library(httr2)

sf_use_s2(FALSE)
dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)

# Ghana's regions (geoBoundaries)
meta <- request("https://www.geoboundaries.org/api/current/gbOpen/GHA/ADM1/") %>%
  req_perform() %>%
  resp_body_json()
regions <- st_read(meta$gjDownloadURL, quiet = TRUE) %>% select(region = shapeName)

# One point every 0.5 degrees (about 55 km) with the points outside Ghana dropped
pts <- st_sf(geometry = st_make_grid(regions, cellsize = 0.5, what = "centers")) %>%
  st_filter(regions) %>%
  st_join(regions)
xy <- st_coordinates(pts)
pts <- pts %>%
  st_drop_geometry() %>%
  mutate(id = row_number(), lon = xy[, 1], lat = xy[, 2])

# Download April-October of one year for one point from the Open-Meteo archive
get_season <- function(lat, lon, year) {
  Sys.sleep(0.3)   # short pause between downloads so the server doesn't block the requests
  j <- request("https://archive-api.open-meteo.com/v1/archive") %>%
    req_url_query(latitude = lat, longitude = lon,
                  start_date = paste0(year, "-04-01"), end_date = paste0(year, "-10-31"),
                  hourly = "temperature_2m,relative_humidity_2m", timezone = "auto") %>%
    req_retry(max_tries = 3) %>%
    req_perform() %>%
    resp_body_json(simplifyVector = TRUE)
  tibble(time = j$hourly$time, temp = j$hourly$temperature_2m, rh = j$hourly$relative_humidity_2m)
}

# Every point for every year from 2017 to 2024
wx <- pts %>%
  crossing(year = 2017:2024) %>%
  mutate(data = pmap(list(lat, lon, year), get_season)) %>%
  unnest(data)

saveRDS(wx, "data/processed/weather_hourly.rds")
saveRDS(regions, "data/processed/regions.rds")
