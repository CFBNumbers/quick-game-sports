# NFL schedule ingestion uses nflverse/nflreadr schedule releases.
# Check the dataset-level license before adding any additional nflverse fields.
fetch_nfl_schedule <- function(season = as.integer(format(Sys.Date(), "%Y"))) {
  schedule <- nflreadr::load_schedules(seasons = season)

  required <- c("game_id", "season", "game_type", "gameday",
                "gametime", "home_team", "away_team")
  missing <- setdiff(required, names(schedule))
  if (length(missing)) {
    stop("NFL schedule is missing expected columns: ",
         paste(missing, collapse = ", "))
  }

  schedule |>
    dplyr::filter(.data$game_type %in% c("REG", "POST")) |>
    dplyr::transmute(
      sport_code = "NFL",
      source_game_id = as.character(.data$game_id),
      season = as.integer(.data$season),
      season_type = dplyr::if_else(.data$game_type == "POST",
                                   "postseason", "regular"),
      game_date = as.character(as.Date(.data$gameday)),
      game_start = NA_character_,
      home_team_code = as.character(.data$home_team),
      away_team_code = as.character(.data$away_team),
      status = "scheduled",
      source_name = "nflverse"
    )
}
