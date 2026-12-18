supabase_request <- function(table, method = "GET", body = NULL,
                             query = list(), prefer = NULL) {
  cfg <- supabase_config()
  url <- paste0(cfg$url, "/rest/v1/", table)

  req <- httr2::request(url) |>
    httr2::req_method(method) |>
    httr2::req_headers(
      apikey = cfg$key,
      Authorization = paste("Bearer", cfg$key),
      Accept = "application/json"
    )

  if (length(query)) {
    req <- do.call(httr2::req_url_query, c(list(req), query))
  }
  if (!is.null(body)) {
    req <- httr2::req_body_json(req, body, auto_unbox = TRUE)
  }
  if (!is.null(prefer)) {
    req <- httr2::req_headers(req, Prefer = prefer)
  }

  resp <- httr2::req_perform(req)
  httr2::resp_check_status(resp)

  txt <- httr2::resp_body_string(resp)
  if (!nzchar(txt)) return(invisible(NULL))
  jsonlite::fromJSON(txt, simplifyVector = FALSE)
}

supabase_upsert <- function(table, rows, on_conflict) {
  if (is.null(rows) || length(rows) == 0) return(invisible(NULL))
  supabase_request(
    table = table,
    method = "POST",
    body = rows,
    query = list(on_conflict = on_conflict),
    prefer = "resolution=merge-duplicates,return=minimal"
  )
}
