# INSTALL AND LOAD PACKAGES ################################

# Install pacman ("package manager") if needed

if (!require("pacman")) install.packages("pacman")

# pacman must already be installed; then load contributed

# packages (including pacman) with pacman

pacman::p_load(tidyverse, lubridate, sf, skimr)

data <- read_tsv("data/GDELT.MASTERREDUCEDV2.TXT")

iraq_df <- data |>
  mutate(Date = ymd(as.character(Date))) |>
  filter(
    # filter on approximate boundary of Iraq - will spatially match later
    ActionGeoLat >= 29.0,
    ActionGeoLat <= 38.5,
    ActionGeoLong >= 38.8,
    ActionGeoLong <= 48.8,
    Date >= '2003-03-19', # official start of combat operations in Iraq
    Date <= '2011-12-31', # max date in SIGACT dataset
    CAMEOCode %in% c(
      170,  # Coerce, not specified below
      180,  # Use unconventional violence, not specified below
      182,  # Physically assault, not specified below
      1823, # Kill by physical assault
      183,  # Conduct suicide, car, or other non-military bombing, not specified below
      1831, # Carry out suicide bombing
      1832, # Carry out vehicular bombing
      1833, # Carry out roadside bombing
      1834, # Carry out location bombing
      185,  # Attempt to assassinate
      186,  # Assassinate
      190,  # Use conventional military force
      193,  # Fight with small arms and light weapons
      194,  # Fight with artillery and tanks
      196,  # Violate ceasefire
      200,  # Use massive unconventional force, not specified below
      202,  # Engage in mass killings
      203  # Engage in ethnic cleansing
    ),
    !is.na(ActionGeoLat),
    !is.na(ActionGeoLong),
    ActionGeoType == 4
  ) |>
  select(
    Date,Source,Target,CAMEOCode,
    ActionGeoType,ActionGeoLat,ActionGeoLong) |>
  mutate(  category_id =
      case_when(
        CAMEOCode %in% c(170,180,182,1823,190,196,200,202,203)
       ~ 3, # Attack
        CAMEOCode %in% c(183,1831,1832,1833,1834) ~ 13, # IED Explosion
        CAMEOCode %in% c(185,186) ~ 2, # Assassination
        CAMEOCode %in% c(193,194) ~ 7, # Direct Fire
        TRUE ~ 23 # N/A
    )
  )

#skim the transformed dataframe
skim(iraq_df)

# read the boundary file
iraq_adm2 <- st_read("data/geoBoundaries-IRQ-ADM2.geojson")

# Convert lat/long events to spatial points
iraq_sf <- iraq_df %>%
  st_as_sf(
    coords = c("ActionGeoLong", "ActionGeoLat"),
    crs = 4326,
    remove = FALSE
  )

# Make boundary CRS match point CRS
iraq_adm2 <- st_transform(
  iraq_adm2,
  st_crs(iraq_sf)
)

# prepare ADM2
adm2 <- iraq_adm2 |>
  select(locality = shapeName, geometry)

# Determine which ADM12 polygon contains each event
iraq_joined <- iraq_sf %>%
  st_join(
    adm2,
    join = st_within
  )

iraq_joined <- iraq_joined %>%
  select(
    Date,
    Source,
    Target,
    CAMEOCode,
    ActionGeoLat,
    ActionGeoLong,
    locality,
    category_id
  ) %>%
  st_drop_geometry() |>
  filter(
    !is.na(locality)
  )

crosswalk <- read_csv("data/geojson_sigact_locality_crosswalk.csv")
dim_localities <- read_csv("data/model/dim_locality.csv")

iraq_joined_output <- iraq_joined |>
  inner_join(crosswalk,by = c("locality"= "geojson_locality"))  |>
  inner_join(dim_localities, by = c("sigact_locality" = "locality")) |>
 select(
   -locality,-sigact_locality,-region,
   -Source, -Target) |>
    #)|>
  rename(
    latitude=ActionGeoLat,
    longitude = ActionGeoLong,
    cameo = CAMEOCode,
    date_of_incident = Date
    )

write.csv(iraq_joined_output, "data/gdelt.csv",row.names = FALSE)

# CLEAN UP ####
# Remove all objects from the global environment
rm(list = ls())

# Unload all non-base (contributed) packages
p_unload(all)

# Close all graphics devices and clear plots
graphics.off()

# Clear the console (similar to Ctrl+L)
cat("\014")
