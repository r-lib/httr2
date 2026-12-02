#' Obfuscate mildly secret information
#'
#' @description
#' Use `obfuscate("value")` to generate a call to `obfuscated()`, which will
#' unobfuscate the value at the last possible moment. Obfuscated values only
#' work in limited locations:
#'
#' * Header values in [req_headers()]
#' * The `password` argument to [req_auth_basic()] and the `token` argument
#'   to [req_auth_bearer_token()]
#' * The `secret` argument to [oauth_client()]
#' * Elements of the `data` argument to [req_body_form()], `req_body_json()`,
#'   and `req_body_multipart()`.
#'
#' Working together this pair of functions provides a way to obfuscate mildly
#' confidential information, like OAuth client secrets. The secret can not be
#' revealed from your inspecting source code, but a skilled R programmer could
#' figure it out with some effort. The main goal is to protect against scraping;
#' there's no way for an automated tool to grab your obfuscated secrets.
#'
#' @param x A string to `obfuscate`, or mark as `obfuscated`.
#' @returns `obfuscate()` prints the `obfuscated()` call to include in your
#'   code. `obfuscated()` returns an S3 class marking the string as obfuscated
#'   so it can be unobfuscated when needed.
#' @seealso [Managing secrets](https://httr2.r-lib.org/articles/secrets.html)
#'   for other (generally better) ways to manage secrets.
#' @export
#' @examples
#' obfuscate("good morning")
#'
#' # Every time you obfuscate you'll get a different value because it
#' # includes 16 bytes of random data which protects against certain types of
#' # brute force attack
#' obfuscate("good morning")
obfuscate <- function(x) {
  check_string(x)

  enc <- secret_encrypt(x, obfuscate_key())
  glue('obfuscated("{enc}")')
}
attr(obfuscate, "srcref") <- "function(x) {}"

#' @export
#' @rdname obfuscate
obfuscated <- function(x) {
  structure(x, class = c("httr2_obfuscated", "httr2_secret"))
}

#' @export
str.httr2_obfuscated <- function(object, ..., nest.lev = 0) {
  str_leading_space(nest.lev)
  cat(glue('obfuscated("{object}")'), "\n", sep = "")
}

#' @export
print.httr2_obfuscated <- function(x, ...) {
  cat(glue('obfuscated("{x}")\n'))
  invisible(x)
}

is_obfuscated <- function(x) {
  inherits(x, "httr2_obfuscated")
}

#' @export
secret_reveal.httr2_obfuscated <- function(x) {
  secret_decrypt(as.character(x), obfuscate_key())
}

#' @export
secret_format.httr2_obfuscated <- function(x) {
  "<REDACTED (obfuscated)>"
}
