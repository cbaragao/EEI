# Iraq Empirical Exposure Indicator

This project combines Iraq incident data and geospatial boundaries in R, builds a star-schema data model, and uses Power BI to present the Empirical Exposure Indicator (EEI). EEI estimates the proportion of calendar days in a selected context that contain at least one qualifying security event.

The repository includes data preparation scripts, supporting lookup and crosswalk files, a Power BI Project (`.pbip`), and the report assets.

## Research context

This repository accompanies the capstone paper **"Places, Types, and Circumstances: Moral Injury, Political Violence Data, and VA Claims Adjudication"** by Chris Aragao.

The paper examines whether standardized political violence data could support disability claims by reducing reliance on detailed, repeated veteran testimony. It focuses on the VA evidentiary requirement that an in-service event be consistent with the **places, types, and circumstances** of the veteran's service.

The project does not prove that an individual veteran experienced a particular event. Instead, EEI provides an empirical measure that a claim could use alongside service records, medical evidence, lay evidence, and adjudicatory judgment.

## Research question

Can political violence data provide standardized evidence for stressor corroboration in mental health claims and reduce administrative burden?

The answer explored in the paper is that a combined primary- and secondary-source event model can help identify periods and locations with a documented pattern of qualifying events. It may help support further claims development or an examination request, while records that lack sufficient corroboration should continue through normal VA research procedures.

## What the project shows

- Overall qualifying-event counts and date coverage
- EEI by region, locality, event category, source, and date range
- Previous-period and next-period EEI comparisons
- Longest streak of consecutive event days
- Rolling three-month event counts
- Geographic maps and filtered report views

The report has five pages:

- **About** - methodology and project context
- **Main** - key metrics and summary views
- **Stage 1** - initial filtering and evidentiary analysis
- **Stage 2** - refined exposure analysis
- **Stage 2 - Over Time** - temporal trends

## Repository layout

```text
.
|-- gdelt.R                         # Prepares GDELT data and joins it to Iraq ADM2 boundaries
|-- iraq_prob.R                     # Cleans SIGACT incident fields and standardizes categories
|-- Capstone.Rproj                  # RStudio project configuration
|-- assets/                         # Report image assets
|-- data/
|   |-- GDELT.MASTERREDUCEDV2.TXT   # Source GDELT event data
|   |-- IQ_SIGACTs.csv              # Source Iraq SIGACT data
|   |-- gdelt.csv                   # Geospatially joined GDELT output
|   |-- cameo_codes.csv             # CAMEO code reference
|   |-- cameo_code_sigact_crosswalk.csv
|   |-- geoBoundaries-IRQ-ADM2.geojson
|   |-- geojson_sigact_locality_crosswalk.csv
|   \-- model/
|       |-- fact_events.csv
|       |-- dim_category.csv
|       |-- dim_locality.csv
|       \-- calendar.csv
\-- iraq/
    |-- iraq_probability.pbip       # Power BI Project entry point
    |-- iraq_probability.Report/    # Report definition
    \-- iraq_probability.SemanticModel/
```

## Methodology

### Empirical Exposure Indicator

EEI is calculated as:

```text
EEI = event days / calendar days
```

An event day has at least one qualifying event in the active report filter context. The result is a value from `0` (no qualifying event days) to `1` (every calendar day has a qualifying event).

The DAX measure is implemented in `iraq_probability.SemanticModel/definition/tables/Metrics.tmdl`. The model also includes comparison measures for the previous and next equal-length periods and a longest event-day streak.

### Proposed evidentiary interpretation

The paper proposes, for interpretive use only, that EEI can be compared with the probabilistic evidentiary standards used in VA claims adjudication:

| Evidentiary standard | Proposed EEI threshold |
| --- | --- |
| Clear and convincing | EEI at least 90% |
| More likely than not | EEI greater than 50% and less than 90% |
| At least as likely as not | EEI equal to 50% |
| Less likely than not | EEI less than 50% |

These thresholds are a research framework, not VA policy or a substitute for adjudicatory judgment. They are intended to guide whether a reported event is consistent with documented exposure patterns.

### GDELT preparation

`gdelt.R`:

1. Reads the reduced GDELT extract.
2. Converts dates and filters the Iraq area and 2003-2011 study period.
3. Selects qualifying CAMEO event codes.
4. Converts event coordinates to spatial points.
5. Spatially joins events to Iraq ADM2 boundaries.
6. Crosswalks geospatial localities to SIGACT localities.
7. Writes `data/gdelt.csv`.

### SIGACT preparation

`iraq_prob.R` reads `IQ_SIGACTs.csv`, standardizes target, attack, force, and date fields, and creates an in-memory `df_import` table containing incident date, category, locality, region, and coordinates.

## Data sources

### SIGACT

The primary source is geo-referenced significant activity data from the Iraq War. The data was obtained from the United States Central Command and made available through the Harvard Dataverse by Andrew Shaver. It is the principal source for military-reported incidents.

The local `data/IQ_SIGACTs.csv` source file is not included in GitHub. It is distributed as part of the replication dataset cited below.

### GDELT

The secondary source is GDELT, the Global Database of Events, Language, and Tone. GDELT extracts and structures event reports from worldwide news reporting and classifies events using CAMEO codes.

The GDELT and SIGACT datasets are combined so that a day with one or more qualifying records is represented by an event-day value of `1`. This day-level grain avoids giving extra weight to duplicate or differently reported records of the same event.

The local `data/GDELT.MASTERREDUCEDV2.TXT` source file is not included in GitHub because of its size. The corresponding dataset and archive are cited below.

## Data availability

The repository does not include the large `IQ_SIGACTs.csv` or `GDELT.MASTERREDUCEDV2.TXT` source files. This README also omits generated or local copies of those files from the repository to keep the project suitable for version control.

APA 7 references:

- GDELT Project. (2013). _GDELT master reduced event dataset, 1979–2013_ [Data set]. https://data.gdeltproject.org/events/GDELT.MASTERREDUCEDV2.1979-2013.zip
- Shaver, A. (2022). _Replication data for: Disorganized political violence: A demonstration case of temperature and insurgency_ (Version 2) [Data set]. Harvard Dataverse. https://doi.org/10.7910/DVN/JRYGFP

## Analysis findings

After data preparation and normalization, the combined fact table contains 309,552 qualifying event records:

- 79.73% from SIGACT
- 20.27% from GDELT
- 18 regions
- 103 localities
- 38 SIGACT categories grouped into four main types
- More than 3,000 distinct reporting days from 2003 through 2011

The report includes time-series, geographic, locality, region, category, and source analysis. Reported event counts increased substantially during 2006-2008 and peaked in the July 2007 three-month rolling average, at 8,364 events.

The paper operationalizes the model through three sample claims personas:

| Persona | Context | Data sources | EEI | Reported standard |
| --- | --- | --- | --- | --- |
| Daniel Reyes | Fallujah, March 15-May 13, 2004 | Primary and secondary | 86.67% | More likely than not |
| Alicia Bennett | Adhamiya, Baghdad, April 1-May 30, 2007 | Primary and secondary | 81.67% | More likely than not |
| Marcus Hill | Nassriya | Secondary only | 31.67% | Less likely than not |

For the first two personas, the combined evidence was strong enough to suggest that their stated events could move forward for examination. The third persona illustrates the need for additional development and independent corroboration when the evidence relies only on a secondary source.

These are illustrative personas, not determinations of actual claim outcomes.

## Requirements

- R and RStudio, or another R environment
- R packages managed by the script through `pacman`
- Power BI Desktop with support for PBIP/TMDL project files
- Internet access for R to install missing packages

The R scripts use:

- `tidyverse`
- `lubridate`
- `sf`
- `skimr`

## Getting started

### 1. Prepare the R data

Open `Capstone.Rproj` in RStudio, set the project working directory to the repository root, and run:

```r
source("gdelt.R")
source("iraq_prob.R")
```

`gdelt.R` writes `data/gdelt.csv`. `iraq_prob.R` produces the cleaned data in memory for inspection.

### 2. Open the Power BI report

Open:

```text
iraq/iraq_probability.pbip
```

in Power BI Desktop.

### 3. Repoint local data sources

The imported Power BI model definitions currently contain absolute file paths from the original `D:\Cloud\OneDrive\Projects\Capstone\data` workspace. If those paths do not match this checkout, update the source expressions in the model `partition` definitions or use Power BI Desktop's data source and refresh settings.

Refresh the model after updating paths.

## Data model

The Power BI model follows a fact/dimension structure:

- `fact_events` - date, category, locality, coordinates, and source
- `dim_category` - event type and category
- `dim_locality` - locality and region
- `calendar` - date table for time filtering and period comparisons
- `Metrics` - report measures, including EEI and rolling counts

Relationships are defined in `iraq_probability.SemanticModel/definition/relationships.tmdl`.

## Data notes

- Data is filtered to the Iraq approximate boundary and incident dates from March 19, 2003 through December 31, 2011.
- GDELT events are restricted to selected CAMEO violence codes and geo-type 4 records.
- Spatial matching uses Iraq ADM2 GeoJSON boundaries.
- Geographic and temporal coverage may differ between the GDELT and SIGACT sources.
- Large source datasets and R temporary files are excluded through `.gitignore`.
- GDELT v1 is a media-derived dataset and may contain duplicate, omitted, or misclassified events.
- SIGACT and GDELT casualty or reporting totals may differ, but the EEI uses occurrence at the event-day and locality grain to reduce the effect of casualty-count differences.
- The report should show primary and combined-source results separately so that adjudicators can identify secondary-only conclusions.

## Intended use and limitations

EEI is an analytical aid for preliminary exposure corroboration. It is not a legal presumption, a probability that a named individual experienced an event, or evidence that a medical diagnosis is service connected.

The paper recommends:

- Retaining normal corroboration research when EEI does not support further development.
- Avoiding reliance on a secondary-source-only result without additional context or independent review.
- Sharing military and open-source political violence data with appropriate VA workflows.
- Considering a common event ontology, such as CAMEO, for current and future reporting.
- Applying the measure to conditions beyond PTSD rather than limiting mental health claims to PTSD-specific procedures.

## Reproducibility and validation

Before treating results as final:

1. Verify source data paths and row counts.
2. Confirm CRS/coordinate values (`EPSG:4326`) for spatial joins.
3. Review locality crosswalk coverage for unmatched boundaries.
4. Validate date boundaries and category mappings.
5. Compare filtered event counts against source records.
