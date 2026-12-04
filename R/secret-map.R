# `secret_map()` and friends are only needed by `req_auth_basic()` and
# `req_auth_bearer_token()`, which must transform the secret (e.g. base64
# encode it) before use while keeping it redacted.
secret_map <- function(x, f) {
  if (is_secret(x)) {
    new_secret_mapped(x, f)
  } else {
    f(x)
  }
}

new_secret_mapped <- function(secret, f) {
  structure(
    list(secret = secret, f = f),
    class = c("httr2_secret_mapped", "httr2_secret")
  )
}

is_secret_mapped <- function(x) {
  inherits(x, "httr2_secret_mapped")
}

#' @export
secret_reveal.httr2_secret_mapped <- function(x) {
  x$f(secret_reveal(x$secret))
}

#' @export
secret_format.httr2_secret_mapped <- function(x) {
  secret_format(x$secret)
}
