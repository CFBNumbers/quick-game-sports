source("R/config.R")
source("R/supabase.R")

message("Checking Supabase configuration...")
cfg <- supabase_config()
stopifnot(grepl("^https://", cfg$url))
message("Supabase URL and secret key are configured.")

message("Checking Supabase REST API...")
result <- supabase_request(
  "sports",
  method = "GET",
  query = list(select = "sport_code,display_name", order = "sport_code.asc")
)
print(result)
message("Smoke test passed.")
