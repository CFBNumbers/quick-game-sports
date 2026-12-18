run_pipeline <- function(sport = "all", year = as.integer(format(Sys.Date(), "%Y"))) {
  sport <- toupper(sport)

  if (sport %in% c("ALL", "NFL")) {
    message("Fetching NFL schedule for ", year)
    nfl <- fetch_nfl_schedule(year)
    publish_games(nfl)
    message("Published ", nrow(nfl), " NFL schedule rows.")
  }

  if (sport %in% c("ALL", "CFB")) {
    message("Fetching CFB schedule for ", year)
    cfb <- fetch_cfb_schedule(year)
    publish_games(cfb)
    message("Published ", nrow(cfb), " CFB schedule rows.")
  }

  if (sport %in% c("ALL", "CBB")) {
    message("Fetching men's college basketball schedule for ", year)
    cbb <- fetch_cbb_schedule(year)
    publish_games(cbb)
    message("Published ", nrow(cbb), " CBB schedule rows.")
  }

  message("Schedule ingestion complete. Team-stat and insight generation are the next implementation milestone.")
  invisible(TRUE)
}
