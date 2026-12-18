required_env <- function(name) {
  value <- Sys.getenv(name, unset = "")
  if (!nzchar(value)) {
    stop("Missing environment variable: ", name, call. = FALSE)
  }
  value
}

supabase_config <- function() {
  list(
    url = sub("/+$", "", required_env("SUPABASE_URL")),
    key = required_env("SUPABASE_SECRET_KEY")
  )
}
