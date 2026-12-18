# Quick Game Sports — Data Engine

Version: 0.1.0  
Purpose: R-based data ingestion and insight generation for the Quick Game Sports iOS app.

## Architecture

- R performs ingestion, standardization, rankings, matchup selection, and publishing.
- Supabase/PostgreSQL stores normalized data and app-ready insights.
- GitHub Actions runs scheduled updates.
- The iOS app (a later project) reads public feed data from Supabase.
- Sports are modular: NFL, CFB, and CBB are the first integrations; NBA and MLB follow.

## Repository setup

1. Create a **private** GitHub repository named `quick-game-sports`.
2. Download and unzip this starter project into the repository root.
3. Open `quick-game-sports.Rproj` in RStudio.
4. Run `renv::init()` once, then install the packages listed in `DESCRIPTION`.
5. Run `renv::snapshot()` and commit `renv.lock`.
6. Create a Supabase project.
7. Run `supabase/schema.sql` in the Supabase SQL Editor.
8. Add GitHub repository Actions secrets:
   - `SUPABASE_URL`
   - `SUPABASE_SECRET_KEY` (preferred current secret key; never expose to app clients)
   - `CFBD_API_KEY` (for CFB API access)
   - `CBBD_API_KEY` (for CBB API access; shares quota with CFBD)
9. Locally, create `.Renviron` using `.Renviron.example` as a template. Never commit `.Renviron`.
10. Run `Rscript scripts/00_smoke_test.R`.

## Local setup

```r
install.packages(c(
  "renv", "httr2", "jsonlite", "dplyr", "purrr", "tibble",
  "readr", "lubridate", "yaml", "glue", "nflreadr"
))
renv::init()
renv::snapshot()
```

After configuring `.Renviron`:

```bash
Rscript scripts/00_smoke_test.R
```

## GitHub Actions

The workflow in `.github/workflows/update-data.yml` is a starter schedule. It runs once daily and supports manual dispatch. It currently runs validation/smoke checks; it does not claim to publish complete NFL/CFB insights until the sport-specific transformations are implemented and tested.

GitHub Actions scheduled workflows can be delayed. The workflow is an automation convenience, not a real-time guarantee.

## Data-source and licensing rules

- NFL: use only datasets whose individual license permits the intended use. Most nflverse data is CC BY 4.0; some FTN-provided datasets are CC BY-SA 4.0 and may impose share-alike requirements. Do not ingest FTN fields into this commercial product until that license has been reviewed and the implications accepted.
- College football (CFBD) and college basketball (CBBD) share a platform and quota pool. Current terms permit commercial and advertising-supported applications, subject to quotas, access restrictions, and redistribution limits. Keep API keys server-side; do not expose raw responses as a standalone dataset or public data mirror.
- NBA and MLB: not enabled in this starter. Verify source terms, commercial display rights, player/team name rights, and logo rights before selecting a provider.
- Team logos, player photos, league marks, and other artwork are separate intellectual-property questions. Do not assume that access to statistics grants artwork rights.

Suggested attribution for NFL data: `Data provided by nflverse.`  
Suggested attribution for college football: `Data provided by CollegeFootballData.com.`

## Data model conventions

- `sport_code`: `NFL`, `CFB`, `NBA`, `MLB`.
- `season`: integer season year.
- `game_date`: date in the competition's local date context, stored as a PostgreSQL `date`.
- `game_start`: timestamp with time zone when known.
- Rankings are within a defined sport/season/statistic population.
- Higher-is-better direction must be standardized in the metric definition.
- Store source and retrieval timestamps with snapshots.
- Store derived insights separately from raw or normalized statistical snapshots.

## Important MVP boundaries

This repository is the data engine foundation, not the completed consumer app. The first milestone is successful connectivity, schema deployment, and validated schedule ingestion. Do not populate the public feed with fabricated values or placeholder rankings.

## Next implementation steps

1. Confirm the Supabase project and deploy schema.
2. Run the smoke test.
3. Implement NFL schedule normalization and upsert.
4. Implement CFB and CBB schedule normalization and upsert.
5. Add team-stat ingestion and metric definitions.
6. Add player selection rules.
7. Add matchup scoring and diversity constraints.
8. Publish feed items for the selected date.
9. Add automated data-quality tests before enabling public display.
