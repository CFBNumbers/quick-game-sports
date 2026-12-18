# Men's college basketball schedule ingestion via CollegeBasketballData.com.
# Season year 2026 represents the 2026-27 season. Verify API fields against the
# current API reference when first running this integration.
fetch_cbb_schedule <- function(season = as.integer(format(Sys.Date(), "%Y"))) {
  api_key <- Sys.getenv("CBBD_API_KEY", unset = "")
  if (!nzchar(api_key)) stop("CBBD_API_KEY is not set.", call. = FALSE)

  resp <- httr2::request("https://api.collegebasketballdata.com/games") |>
    httr2::req_headers(Authorization = paste("Bearer", api_key)) |>
    httr2::req_url_query(season = season) |>
    httr2::req_perform()
  httr2::resp_check_status(resp)
  dat <- tibble::as_tibble(httr2::resp_body_json(resp, simplifyVector = TRUE))

  required <- c("id", "season", "startDate", "homeTeam", "awayTeam")
  missing <- setdiff(required, names(dat))
  if (length(missing)) stop("CBBD response missing fields: ", paste(missing, collapse = ", "),
                             ". Check current API response and update mapper.")

  tibble::tibble(
    sport_code = "CBB", source_game_id = as.character(dat$id),
    season = as.integer(dat$season), season_type = "regular",
    game_date = as.character(as.Date(dat$startDate)),
    game_start = as.character(dat$startDate),
    home_team_code = as.character(dat$homeTeam),
    away_team_code = as.character(dat$awayTeam),
    status = "scheduled", source_name = "CollegeBasketballData.com"
  )
}
