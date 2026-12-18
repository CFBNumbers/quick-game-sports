fetch_cfb_schedule <- function(year = as.integer(format(Sys.Date(), "%Y")),
                               season_type = "regular") {
  api_key <- Sys.getenv("CFBD_API_KEY", unset = "")
  if (!nzchar(api_key)) {
    stop("CFBD_API_KEY is not set. Obtain a key from CollegeFootballData.com.",
         call. = FALSE)
  }

  resp <- httr2::request("https://api.collegefootballdata.com/games") |>
    httr2::req_headers(Authorization = paste("Bearer", api_key)) |>
    httr2::req_url_query(year = year, seasonType = season_type) |>
    httr2::req_perform()

  httr2::resp_check_status(resp)
  dat <- httr2::resp_body_json(resp, simplifyVector = TRUE)
  dat <- tibble::as_tibble(dat)

  required <- c("id", "season", "startDate", "homeTeam", "awayTeam")
  missing <- setdiff(required, names(dat))
  if (length(missing)) {
    stop("CFBD schedule response is missing expected fields: ",
         paste(missing, collapse = ", "))
  }

  tibble::tibble(
    sport_code = "CFB",
    source_game_id = as.character(dat$id),
    season = as.integer(dat$season),
    season_type = season_type,
    game_date = as.character(as.Date(dat$startDate)),
    game_start = as.character(dat$startDate),
    home_team_code = as.character(dat$homeTeam),
    away_team_code = as.character(dat$awayTeam),
    status = "scheduled",
    source_name = "CollegeFootballData.com"
  )
}
