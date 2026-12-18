normalize_team_code <- function(x) {
  toupper(gsub("[^A-Za-z0-9]", "", x))
}

make_game_key <- function(sport_code, source_game_id) {
  paste(toupper(sport_code), as.character(source_game_id), sep = ":")
}

as_iso_utc <- function(x) {
  if (inherits(x, "POSIXt")) {
    format(as.POSIXct(x, tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  } else {
    NA_character_
  }
}
