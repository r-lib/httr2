#' Safely include secrets in a request
#'
#' @description
#' These functions create *secrets*: recipes for obtaining a credential that
#' httr2 resolves only when the request is performed. Secrets are redacted
#' wherever httr2 displays them (e.g. in [print()], [req_dry_run()], and
#' [req_verbose()]), so they can't leak into console output or log files.
#'
#' There are four ways to store secrets:
#'
#' * Use `secret_envvar()` to retrieve the value of an environment variable.
#'
#' * Use a zero-argument function to retrieve credentials stored other ways,
#'   e.g. `\() keyring::key_get("example")`. Avoid `\() value` as that will
#'   be serialized; instead use `secret_value()` described next.
#'
#' * Use `secret_value()` if you already have a value. It's better to retrieve
#'   values dynamically, but `secret_value()` is better than embedding the value
#'   directly in the request and it can never be written to disk (since it is
#'   embedded in a weak ref).
#'
#' * Use `obfuscated()` for mildly secret values that must be embedded in
#'   package code, like OAuth client secrets. See [obfuscate()]; the options
#'   above are generally better.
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
#' Sys.setenv(HTTR2_EXAMPLE_TOKEN = "token123")
#'
#' # Read the token from an env var at perform time:
#' request("http://example.com") |>
#'   req_auth_bearer_token(secret_envvar("HTTR2_EXAMPLE_TOKEN")) |>
#'   req_dry_run()
#'
#' Sys.unsetenv("HTTR2_EXAMPLE_TOKEN")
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
secret_reveal.httr2_secret_value <- function(x) {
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
  value
}

#' @export
secret_format.httr2_secret_value <- function(x) {
  "<REDACTED>"
}

#' @export
format.httr2_secret_value <- function(x, ...) {
  secret_format.httr2_secret_value(x)
}
#' @export
print.httr2_secret_value <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}
#' @export
str.httr2_secret_value <- function(object, ..., nest.lev = 0) {
  str_leading_space(nest.lev)
  cat(secret_format.httr2_secret_value(object), "\n", sep = "")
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


is_secret_envvar <- function(x) {
  inherits(x, "httr2_secret_envvar")
}

#' @export
secret_reveal.httr2_secret_envvar <- function(x) {
  x()
}

#' @export
secret_format.httr2_secret_envvar <- function(x) {
  paste0("<REDACTED (env: ", fn_env(x)$name, ")>")
}

#' @export
format.httr2_secret_envvar <- function(x, ...) {
  secret_format.httr2_secret_envvar(x)
}
#' @export
print.httr2_secret_envvar <- function(x, ...) {
  cat(format(x), "\n", sep = "")
  invisible(x)
}
#' @export
str.httr2_secret_envvar <- function(object, ..., nest.lev = 0) {
  str_leading_space(nest.lev)
  cat(secret_format.httr2_secret_envvar(object), "\n", sep = "")
}

#' @export
secret_reveal.function <- function(x) {
  value <- x()
  if (!is_string(value)) {
    cli::cli_abort(
      "A secret must resolve to a single string, not {obj_type_friendly(value)}."
    )
  }
  value
}

#' @export
secret_format.function <- function(x) {
  "<REDACTED (on-demand)>"
}
