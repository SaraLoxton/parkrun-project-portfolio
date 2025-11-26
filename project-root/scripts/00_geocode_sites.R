# A script for geocoding the sites, for this question "Does the distance between Parkrun locations predict the amount of mixing of people between those locations?"

install.packages("tidyverse", "tidygeocoder", "readr")
library(tidyverse)
library(tidygeocoder)
library(readr)

# Ensure deliverables folder exists in the project root
if (!dir.exists("project-root/deliverables")) {
  dir.create("project-root/deliverables", recursive = TRUE)
  message("Created 'project-root/deliverables/' folder in project root.")
}

events <- c("broadpark","foster","hagley","halswellquarry","pegasus","riverlution","scarborough")

queries <- tibble(
  parkrun_name = events,
  q = paste(events, "parkrun, Christchurch, New Zealand")
)

# 1) OSM geocode, then rename whatever comes back to latitude/longitude
res <- queries %>%
  geocode(
    address      = q,
    method       = "osm",
    lat          = lat,          # temporary column names
    long         = lon,
    limit        = 1,
    custom_query = list(countrycodes = "NZ"),
    min_time     = 2
  ) %>%
  rename(latitude = lat, longitude = lon)

# 2) Retry missing rows with ArcGIS, again renaming to latitude/longitude
if (any(is.na(res$latitude) | is.na(res$longitude))) {
  retry <- res %>%
    filter(is.na(latitude) | is.na(longitude)) %>%
    select(parkrun_name, q) %>%             # keep the query text
    geocode(
      address  = q,
      method   = "arcgis",
      lat      = lat,
      long     = lon,
      limit    = 1
    ) %>%
    rename(latitude = lat, longitude = lon) %>%
    select(parkrun_name, latitude, longitude)
  
  # merge back, preferring OSM where it worked
  res <- res %>%
    left_join(retry, by = "parkrun_name", suffix = c(".osm", ".arc")) %>%
    mutate(
      latitude  = coalesce(latitude.osm,  latitude.arc),
      longitude = coalesce(longitude.osm, longitude.arc)
    ) %>%
    select(parkrun_name, latitude, longitude)
}

# Helpful sanity check
message("Columns: ", paste(names(res), collapse = ", "))
print(res)

write_csv(res, "project-root/deliverables/parkrun_sites.csv")
