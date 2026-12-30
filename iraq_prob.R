# INSTALL AND LOAD PACKAGES ################################

# Install pacman ("package manager") if needed
if (!require("pacman")) install.packages("pacman")

# pacman must already be installed; then load contributed
# packages (including pacman) with pacman
pacman::p_load(tidyverse)

df <- read.csv("data/IQ_SIGACTs.csv")

print(head(df))

df_clean <- df |>
  mutate(
    tgtcat =
      case_match(
        tgtcat,
        "'\"None Sel" ~ "N/A",
        "'\"None Selected\"" ~ "N/A",
        "<Unknown>" ~ "N/A",
        "Base" ~ "Base/Station",
        "Base/Stati" ~ "Base/Station",
        "Building/H" ~ "Building/Health/Education",
        "Building/Health/Edu" ~ "Building/Health/Education",
        "Civi convoy excort" ~ "Civilian Convoy/Escort",
        "Civilian Co" ~ "Civilian Convoy/Escort",
        "Civilian co" ~ "Civilian Convoy/Escort",
        "Civilian convoy" ~ "Civilian Convoy/Escort",
        "Governme" ~ "Government",
        "ING patrol" ~ "ING Patrol",
        "IPS ?" ~ "IPS",
        "IPS MOVEMENT" ~ "IPS Movement",
        "ISF base" ~ "ISF Base",
        "ISF patrol" ~ "ISF Patrol",
        "IZ civilian" ~ "IZ Civilian",
        "Individual" ~ "Individual(s)",
        "Individuals" ~ "Individual(s)",
        "Infras" ~ "Infrastructure",
        "IPS base" ~ "IPS Base",
        "MN civilian" ~ "MN Civilian",
        "MN civilian convoy" ~ "MN Civilian Convoy",
        "MNF Conv" ~ "MNF Convoy",
        "MNF Patro" ~ "MNF Patrol",
        "MNF aircra" ~ "MNF Aircraft",
        "MNF aircraft" ~ "MNF Aircraft",
        "MNF base" ~ "MNF Base",
        "MNF base + patrol" ~ "MNF Base & Patrol",
        "MNF convoy" ~ "MNF Convoy",
        "MNF movement" ~ "MNF Movement",
        "MNF patro" ~ "MNF Patrol",
        "MNF patrol" ~ "MNF Patrol",
        "NULL" ~ "N/A",
        "Nil"~ "N/A",
        "OP" ~ "Observation Post",
        "None" ~ "N/A",
        "None Selec" ~ "N/A",
        "None Selected" ~ "N/A",
        "Other  Infrastructure" ~ "Other Infrastructure",
        "Other Coalition Civilian Organisation" ~ "Other Coalition Civilian Organization",
        "Polling station" ~ "Polling Station",
        "Power  Infrastructure" ~ "Power Infrastructure",
        "Power Stat" ~ "Power Station",
        "Security" ~ "Security/Justice",
        "Security/Ju" ~ "Security/Justice",
        "TCP" ~ "Traffic Control Point",
        "Trans/Com" ~ "Transportation/Communications",
        "Trans/Comm" ~ "Transportation/Communications",
        "Transport" ~ "Transportation/Communications",
        "Unit/Grou" ~ "Unit/Group",
        "Unknown" ~ "N/A",
        "Water Infr" ~ "Water Infrastructure",
        "Water/Wa" ~ "Water/Waste",
        "" ~ "N/A",
        .default = tgtcat
      ),
      target =
        case_match(
          target,
          "Base" ~ "Base/Station",
          "Civilian" ~ "Civilian(s)",
          "Civilians" ~ "Civilian(s)",
          "Governme" ~ "Government",
          "Host Natio" ~ "Host Nation - Undefined",
          "Host Nation" ~ "Host Nation - Undefined",
          "Host Nation Civilian" ~ "Host Nation - Civilian",
          "Host Nation Government" ~ "Host Nation - Government",
          "Infrastruct" ~ "Infrastructure",
          "NULL" ~ "N/A",
          "None" ~ "N/A",
          "None Selec" ~ "N/A",
          "None Selected" ~ "N/A",
          "Private Security Det" ~ "Private Security Detachment",
          "UNK" ~ "N/A",
          "none" ~ "N/A",
          "" ~ "N/A",
          .default = target
        ),
      force_type =
        case_match(
          force_type,
          "AIF" ~ "Anti-Iraqi Forces",
          "CF" ~ "Coalition Forces",
          "CIV" ~ "Civilian",
          "NULL" ~ "N/A",
          "None Selected" ~ "N/A",
          "" ~ "N/A",
          .default = force_type
        ),
      attack_on =
        case_match(
          attack_on,
          "CF" ~ "Coalition Forces",
          "Civilian" ~ "Civilian(s)",
          "Civilians" ~ "Civilian(s)",
          "Coalition" ~ "Coalition Forces",
          "ENEMY" ~ "Enemy",
          "Host Nation" ~ "Host Nation - Undefined",
          "Host Nation Military" ~ "Host Nation - Military",
          "Infastructure" ~ "Infrastructure",
          "NULL" ~ "N/A",
          "None Selected" ~ "N/A",
          "" ~ "N/A",
          .default = attack_on
        ),
    date_of_incident = as.Date(doi, format = "%d-%b-%y"),
    latitude = as.numeric(mgrs_Y),
    longitude = as.numeric(mgrs_X)
  ) |>
  rename(locality = ADM3NAME,region = ADM2NAME)

df_import <- df_clean |>
  select(date_of_incident,category,locality, region, latitude, longitude)

print(df_import)
