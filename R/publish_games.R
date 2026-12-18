publish_games <- function(games) {
  if (nrow(games) == 0) return(invisible(NULL))

  # The database uses source_game_key as the stable cross-source identifier.
  rows <- lapply(seq_len(nrow(games)), function(i) {
    x <- games[i, ]
    list(
      sport_code = x$sport_code,
      source_game_id = x$source_game_id,
      source_game_key = make_game_key(x$sport_code, x$source_game_id),
      season = x$season,
      season_type = x$season_type,
      game_date = x$game_date,
      game_start = if (is.na(x$game_start)) NULL else x$game_start,
      home_team_source_name = x$home_team_code,
      away_team_source_name = x$away_team_code,
      status = x$status,
      source_name = x$source_name
    )
  })

  supabase_upsert("games", rows, "source_game_key")
}
