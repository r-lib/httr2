#' Safely include secrets in a request
#'
#' @description
#' These functions create *secrets*: recipes for obtaining a credential that
#' httr2 resolves only when the request is performed. Secrets are redacted
#' wherever httr2 displays them (e.g. in [print()], [req_dry_run()], and
#' [req_verbose()]), so they can't leak into console output or log files.
#'
#' There are three ways to store secrets:
#'
#' * Use `secret_envvar()` to retrieve the value of an environment variable.
#'
#' * Use a zero-argument function to retrieve credentials stored other ways,
#'   e.g. `\() keyring::key_get("example")`.
#'
#' * Use `secret_value()` if you already have a value. It's better to retrieve
#'   values dynamically, but `secret_value()` is better than embedding the value
#'   directly in the request because it's always redacted and because it's
#'   stored in weak reference, it can never be written to disk.
#'
#' Secrets can be used in [req_headers()], [req_auth_basic()],
#' [req_auth_bearer_token()], [req_auth_aws_v4()], [oauth_client()], and in
#' the bodies of [req_body_json()], [req_body_form()], and
#' [req_body_multipart()].
#'
#' @param x A string to store.
#' @param name The name of an environment variable.
#' @seealso [Managing secrets](https://httr2.r-lib.org/articles/secrets.html)
#'   for a full overview of working with secrets.
#' @export
#' @examples
#' # In real life, set the env var in your .Renviron, not with Sys.setenv()
#' Sys.setenv(EXAMPLE_TOKEN = "token123")
#'
#' # Read the token from an env var at perform time:
#' request("http://example.com") |>
#'   req_auth_bearer_token(secret_envvar("EXAMPLE_TOKEN")) |>
#'   req_dry_run()
secret_value <- function(x) {
  check_string(x)
  env <- new_environment()
  env$ref <- new_weakref(env, x)
  structure(env, class = c("httr2_secret_value", "httr2_secret"))
}

is_secret_value <- function(x) {
  inherits(x, "httr2_secret_value")
}

is_secret_dropped <- function(x) {
  is_secret_value(x) && is.null(rlang::wref_value(x$ref))
}

#' @export
format.httr2_secret_value <- function(x, ...) {
  secret_format(x)
}
#' @export
print.httr2_secret_value <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}
#' @export
str.httr2_secret_value <- function(object, ..., nest.lev = 0) {
  str_leading_space(nest.lev)
  cat(secret_format(object), "\n", sep = "")
}

#' @export
#' @rdname secret_value
secret_envvar <- function(name) {
  check_string(name, allow_empty = FALSE)
  structure(
    function() envvar_get(name),
    class = c("httr2_secret_envvar", "httr2_secret", "function")
  )
}

is_secret_envvar <- function(x) {
  inherits(x, "httr2_secret_envvar")
}

#' @export
format.httr2_secret_envvar <- function(x, ...) {
  secret_format(x)
}
#' @export
print.httr2_secret_envvar <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}
#' @export
str.httr2_secret_envvar <- function(object, ..., nest.lev = 0) {
  str_leading_space(nest.lev)
  cat(secret_format(object), "\n", sep = "")
}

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

# Recursively resolve every secret in `x`
secrets_resolve <- function(x, handle = c("reveal", "redact", "remove")) {
  handle <- arg_match(handle)
  secrets_resolve_rec(x, handle)
}
secrets_resolve_rec <- function(x, handle) {
  if (is_secret(x)) {
    switch(
      handle,
      reveal = secret_reveal(x),
      redact = secret_format(x),
      remove = NULL
    )
  } else if (is.list(x)) {
    x[] <- lapply(x, secrets_resolve_rec, handle = handle)
    x
  } else {
    x
  }
}

secret_reveal <- function(x) {
  if (is_secret_mapped(x)) {
    value <- x$f(secret_reveal(x$secret))
  } else if (is_secret_value(x)) {
    value <- rlang::wref_value(x$ref)
    if (is.null(value)) {
      cli::cli_abort(
        c(
          "A {.fn secret_value} is no longer available.",
          i = "Secret values are removed when a request is saved; re-create it."
        ),
        class = "httr2_secret_dropped"
      )
    }
  } else if (is_obfuscated(x)) {
    value <- secret_decrypt(as.character(x), obfuscate_key())
  } else if (is.function(x)) {
    value <- x()
  } else {
    cli::cli_abort("Unknown secret type.", .internal = TRUE)
  }

  if (!is_string(value)) {
    cli::cli_abort(
      "A secret must resolve to a single string, not {obj_type_friendly(value)}."
    )
  }
  value
}

secret_format <- function(x) {
  if (is_secret_mapped(x)) {
    secret_format(x$secret)
  } else if (is_secret_value(x)) {
    "<REDACTED>"
  } else if (is_obfuscated(x)) {
    "<REDACTED (obfuscated)>"
  } else if (is_secret_envvar(x)) {
    paste0("<REDACTED (env: ", fn_env(x)$name, ")>")
  } else {
    "<REDACTED (on-demand)>"
  }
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

envvar_get <- function(name, call = caller_env()) {
  value <- Sys.getenv(name)
  if (identical(value, "")) {
    msg <- cli::format_inline("Can't find env var {.envvar {name}}.")
    if (is_testing()) {
      testthat::skip(msg)
    } else {
      cli::cli_abort(msg, class = "httr2_secret_missing", call = call)
    }
  }
  value
}
