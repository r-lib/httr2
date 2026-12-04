#' Translate a httr2 request to a curl command
#'
#' Convert a httr2 request object to an approximate curl command line call.
#' This is useful for debugging, for sharing a request with someone who doesn't
#' use R, or for handing off to another tool.
#'
#' @inheritParams req_perform
#' @inheritParams req_get_body
#' @return A string containing the curl command.
#' @seealso [curl_translate()] to translate in the other direction.
#' @export
#' @examples
#' # Basic GET request
#' request("https://httpbin.org/get") |>
#'   httr2_translate()
#'
#' # POST with JSON body
#' request("https://httpbin.org/post") |>
#'   req_body_json(list(name = "value")) |>
#'   httr2_translate()
#'
#' # Secrets are redacted by default, but can be revealed
#' request("https://example.com") |>
#'   req_headers_redacted(Authorization = "secret") |>
#'   httr2_translate(secrets = "reveal")
httr2_translate <- function(
  req,
  secrets = c("redact", "reveal"),
  obfuscated = deprecated()
) {
  check_request(req)
  if (lifecycle::is_present(obfuscated)) {
    lifecycle::deprecate_warn(
      "1.4.0",
      "httr2_translate(obfuscated)",
      "httr2_translate(secrets)"
    )
    secrets <- obfuscated
  }
  secrets <- arg_match(secrets)

  if (secrets == "redact") {
    req <- req_secrets_redact(req)
  }
  req <- req_prepare(req)
  req <- auth_sign(req)

  body <- curl_body(req, secrets)
  args <- c(
    dquote(req_get_url(req)),
    curl_method(req, has_body = !is.null(body)),
    curl_headers(req, secrets),
    curl_options(req),
    body
  )
  indent <- c("", rep("  ", length(args) - 1))
  backslash <- c(rep(" \\", length(args) - 1), "")
  out <- paste0("curl ", paste0(indent, args, backslash, collapse = "\n"))

  structure(out, class = "httr2_cmd")
}

curl_method <- function(req, has_body = FALSE) {
  method <- req_get_method(req)
  if (method == "GET" || (method == "POST" && has_body)) {
    NULL
  } else if (method == "HEAD") {
    "--head"
  } else {
    paste0("--request ", method)
  }
}

curl_headers <- function(req, secrets = c("redact", "reveal")) {
  secrets <- arg_match(secrets)

  headers <- req_get_headers(req, secrets = secrets)
  if (is_empty(headers)) {
    return(NULL)
  }
  paste0("--header ", dquote(paste0(names(headers), ": ", unlist(headers))))
}

curl_options <- function(req) {
  options <- req$options

  known_options <- c(
    "timeout_ms", # req_timeout()
    "connecttimeout", # req_timeout()
    "proxy", # req_proxy()
    "proxyport", # req_proxy()
    "proxyuserpwd", # req_proxy()
    "useragent", # req_user_agent()
    "followlocation",
    "verbose", # req_verbose()
    "cookiejar", # req_cookie_preserve()
    "cookiefile", # req_cookie_preserve()
    "cookie" # req_cookies_set()
  )
  # R callbacks and the like, with no command line equivalent
  ignored_options <- c(
    "debugfunction", # req_verbose()
    "xferinfofunction", # req_progress()
    "noprogress", # req_progress()
    "proxyauth", # req_proxy()
    "forbid_reuse", # req_verbose_test()
    "nobody", # req_method_apply()
    "customrequest", # req_method_apply()
    "post", # req_body_apply()
    "postfieldsize", # req_body_apply()
    "postfields", # req_body_apply()
    "readfunction", # req_body_apply()
    "seekfunction", # req_body_apply()
    "postfieldsize_large" # req_body_apply()
  )
  unknown <- setdiff(names(options), c(known_options, ignored_options))
  if (length(unknown) > 0) {
    cli::cli_warn("Can't translate option{?s} {.val {unknown}}.")
  }

  args <- lapply(names(options), function(name) {
    value <- options[[name]]
    switch(
      name,
      timeout_ms = paste0("--max-time ", value / 1000),
      connecttimeout = paste0("--connect-timeout ", value),
      proxy = paste0(
        "--proxy ",
        dquote(paste0(c(value, options$proxyport), collapse = ":"))
      ),
      proxyuserpwd = paste0("--proxy-user ", dquote(value)),
      useragent = paste0("--user-agent ", dquote(value)),
      verbose = if (value) "--verbose",
      cookiejar = paste0("--cookie-jar ", dquote(value)),
      cookiefile = paste0("--cookie ", dquote(value)),
      cookie = paste0("--cookie ", dquote(value))
    )
  })

  # httr2 follows redirects by default, but command line curl doesn't
  follow <- if (!isFALSE(options$followlocation)) "--location"

  c(follow, unlist(args))
}

curl_body <- function(req, secrets = c("redact", "reveal")) {
  secrets <- arg_match(secrets)

  body <- req_get_body(req, secrets = secrets)
  if (is.null(body)) {
    return(NULL)
  }
  type <- req_get_body_type(req)
  if (type == "raw") {
    cli::cli_abort("Can't translate a request with a raw body.", call = NULL)
  }

  c(
    curl_content_type(req, type),
    curl_body_data(body, type, params = req$body$params)
  )
}

# Skip if Content-Type is already set as a header
curl_content_type <- function(req, type) {
  if ("content-type" %in% tolower(names(req_get_headers(req)))) {
    return(NULL)
  }

  content_type <- req$body$content_type %||%
    switch(
      type,
      json = "application/json",
      form = "application/x-www-form-urlencoded"
    )
  if (is.null(content_type) || !nzchar(content_type)) {
    return(NULL)
  }
  paste0("--header ", dquote(paste0("Content-Type: ", content_type)))
}

curl_body_data <- function(body, type, params = list(auto_unbox = TRUE)) {
  switch(
    type,
    string = paste0("--data ", dquote(body)),
    file = paste0("--data-binary ", dquote(paste0("@", body))),
    json = paste0("--data ", dquote(exec(jsonlite::toJSON, body, !!!params))),
    form = paste0("--data ", dquote(url_query_build(body))),
    multipart = curl_body_multipart(body)
  )
}

curl_body_multipart <- function(body) {
  unlist(map2(names(body), body, curl_body_multipart_field), use.names = FALSE)
}

curl_body_multipart_field <- function(name, value) {
  if (inherits(value, "form_file")) {
    spec <- paste0(name, "=@", curl_form_quote(value$path))
    if (!is.null(value$type)) {
      spec <- paste0(spec, ";type=", value$type)
    }
    if (!is.null(value$name)) {
      spec <- paste0(spec, ";filename=", curl_form_quote(value$name))
    }
    paste0("--form ", dquote(spec))
  } else if (inherits(value, "form_data")) {
    type <- value$type
    value <- rawToChar(value$value)
    if (is.null(type)) {
      paste0("--form-string ", dquote(paste0(name, "=", value)))
    } else {
      spec <- paste0(name, "=", curl_form_quote(value), ";type=", type)
      paste0("--form ", dquote(spec))
    }
  } else {
    paste0("--form-string ", dquote(paste0(name, "=", value)))
  }
}

curl_form_quote <- function(x) {
  paste0('"', gsub('(["\\\\])', "\\\\\\1", x), '"')
}

dquote <- function(x) {
  ifelse(
    grepl("[^A-Za-z0-9._~:/@%+=,-]", x),
    paste0("'", gsub("'", "'\"'\"'", x, fixed = TRUE), "'"),
    x
  )
}
