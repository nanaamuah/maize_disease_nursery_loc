# This script counts disease risk days at each point and pick out the hotspots
library(sf)
library(dplyr)
library(ggplot2)

dir.create("outputs", showWarnings = FALSE)

# My weather rule: an hour is favourable when humidity is at least RH_MIN and the
# temperature is between T_MIN and T_MAX; a day is a risk day when it has at least HOURS such hours
RH_MIN <- 90
T_MIN  <- 18
T_MAX  <- 27
HOURS  <- 6

wx      <- readRDS("data/processed/weather_hourly.rds")
regions <- readRDS("data/processed/regions.rds")

# 1. Mark each hour as favourable (TRUE) or not (FALSE)
hours <- wx %>%
  mutate(date = as.Date(substr(time, 1, 10)),
         fav  = rh >= RH_MIN & temp >= T_MIN & temp <= T_MAX)

# 2. Number of favourable hours in each day
days <- hours %>%
  group_by(id, region, lon, lat, year, date) %>%
  summarise(fav_hours = sum(fav, na.rm = TRUE), .groups = "drop")

# 3. Number of risk days in each season
seasons <- days %>%
  group_by(id, region, lon, lat, year) %>%
  summarise(risk_days = sum(fav_hours >= HOURS), .groups = "drop")

# 4. Average over the 8 seasons, and how much it changes from year to year (CV)
site <- seasons %>%
  group_by(id, region, lon, lat) %>%
  summarise(mean_days = mean(risk_days), cv = sd(risk_days) / mean(risk_days), .groups = "drop")

# 5. Hotspot = in the top 25% for risk days AND below the median CV (high and steady pressure)
cut_days <- quantile(site$mean_days, 0.75)
cut_cv   <- median(site$cv, na.rm = TRUE)
site <- site %>% mutate(hotspot = mean_days >= cut_days & cv <= cut_cv)
write.csv(site, "outputs/site_pressure.csv", row.names = FALSE)

# Map of risk days, with hotspots as triangles
ggplot() +
  geom_sf(data = regions, fill = "grey95") +
  geom_sf(data = st_as_sf(site, coords = c("lon", "lat"), crs = 4326),
          aes(colour = mean_days, shape = hotspot), size = 3) +
  scale_colour_viridis_c(name = "Risk days per season") +
  labs(title = "Weather-based maize disease pressure, Ghana, Apr-Oct 2017-2024") +
  theme_minimal()
ggsave("outputs/pressure_map.png", width = 6, height = 7, dpi = 200)

# Risk days against year-to-year variation; dashed lines are the hotspot cut-offs
ggplot(site, aes(mean_days, cv)) +
  geom_point() +
  geom_vline(xintercept = cut_days, linetype = 2) +
  geom_hline(yintercept = cut_cv, linetype = 2) +
  labs(x = "Mean risk days per season", y = "Year-to-year variation (CV)") +
  theme_minimal()
ggsave("outputs/mean_vs_cv.png", width = 6, height = 4.5, dpi = 200)
