args <- commandArgs(trailingOnly = TRUE)
sport <- if (length(args) >= 1) args[[1]] else Sys.getenv("SPORT", "all")
year <- if (length(args) >= 2) as.integer(args[[2]]) else as.integer(format(Sys.Date(), "%Y"))

source("R/config.R")
source("R/supabase.R")
source("R/normalize.R")
source("R/ingest_nfl.R")
source("R/ingest_cfb.R")
source("R/ingest_cbb.R")
source("R/publish_games.R")
source("R/run_pipeline.R")

run_pipeline(sport = sport, year = year)
