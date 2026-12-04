is_secret <- function(x) {
  is.function(x) || inherits(x, "httr2_secret")
}

# Reveal a dynamic secret and store the result as a static `secret_value()`,
# so retrieval happens once and the value stays redacted.
secret_freeze <- function(x) {
  if (is_secret(x) && !is_secret_value(x)) {
    secret_value(secret_reveal(x))
  } else {
    x
  }
}

# Replace every header and body secret with a redacted placeholder, so a
# request can be previewed without calling any credential provider. Headers
# stay secrets so they remain marked as redacted.
req_secrets_redact <- function(req) {
  req$headers[] <- lapply(req$headers, function(x) {
    if (is_secret(x)) secret_value(secret_format(x)) else x
  })
  req$body$data <- req_get_body(req, "redact")
  req
}

# Does `x` contain any secrets, at any depth?
has_secrets <- function(x) {
  if (is_secret(x)) {
    TRUE
  } else if (is.list(x)) {
    any(vapply(x, has_secrets, logical(1)))
  } else {
    FALSE
  }
}

# Recursively resolve every secret in `x`
secrets_resolve <- function(x, handle = "reveal") {
  if (is_secret(x)) {
    switch(
      handle,
      reveal = secret_reveal(x),
      redact = secret_format(x),
      remove = NULL,
      cli::cli_abort("Invalid handle {handle}.", .internal = TRUE)
    )
  } else if (is.list(x)) {
    x[] <- lapply(x, secrets_resolve, handle = handle)
    x
  } else {
    x
  }
}

secret_reveal <- function(x) {
  UseMethod("secret_reveal")
}

secret_format <- function(x) {
  UseMethod("secret_format")
}

check_string_or_secret <- function(
  x,
  ...,
  allow_null = FALSE,
  arg = caller_arg(x),
  call = caller_env()
) {
  if (is_secret(x)) {
    return(invisible(x))
  }
  check_string(x, ..., allow_null = allow_null, arg = arg, call = call)
}
