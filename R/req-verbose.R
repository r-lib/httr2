#' Show extra output when request is performed
#'
#' @description
#' `req_verbose()` uses the following prefixes to distinguish between
#' different components of the HTTP requests and responses:
#'
#' * `* ` informative curl messages
#' * `->` request headers
#' * `>>` request body
#' * `<-` response headers
#' * `<<` response body
#'
#' @inheritParams req_perform
#' @param header_req,header_resp Show request/response headers?
#' @param body_req,body_resp Show request/response bodies? When the response
#'   body is compressed, this will show the number of bytes received in
#'   each "chunk".
#' @param info Show informational text from curl? This is mainly useful
#'   for debugging https and auth problems, so is disabled by default.
#' @param secrets What to do with [secrets][secret_value()] in headers and the
#'   request body?
#'   * `"redact"` (the default) replaces them with `<REDACTED>`. Secret values
#'     in the request body are matched in their raw, URL-encoded, and
#'     JSON-escaped forms, so the rest of the body is shown exactly as sent.
#'   * `"reveal"` shows their values.
#' @param redact_headers `r lifecycle::badge("deprecated")` Use `secrets`
#'   instead.
#' @seealso [req_perform()] which exposes a limited subset of these options
#'   through the `verbosity` argument and [with_verbosity()] which allows you
#'   to control the verbosity of requests deeper within the call stack.
#' @returns A modified HTTP [request].
#' @export
#' @examples
#' # Use `req_verbose()` to see the headers that are sent back and forth when
#' # making a request
#' resp <- request("https://httr2.r-lib.org") |>
#'   req_verbose() |>
#'   req_perform()
#'
#' # Or use one of the convenient shortcuts:
#' resp <- request("https://httr2.r-lib.org") |>
#'   req_perform(verbosity = 1)
req_verbose <- function(
  req,
  header_req = TRUE,
  header_resp = TRUE,
  body_req = FALSE,
  body_resp = FALSE,
  info = FALSE,
  secrets = c("redact", "reveal"),
  redact_headers = deprecated()
) {
  check_request(req)
  if (lifecycle::is_present(redact_headers)) {
    lifecycle::deprecate_warn(
      "1.4.0",
      "req_verbose(redact_headers)",
      "req_verbose(secrets)"
    )
    secrets <- if (redact_headers) "redact" else "reveal"
  }
  secrets <- arg_match(secrets)

  # force all arguments
  list(header_req, header_resp, body_req, body_resp, info, secrets)

  body_redactor <- NULL

  debug <- function(type, msg) {
    # Set in req_prepare()
    headers <- req$state$headers

    # Any other event means the request body has been fully sent
    if (type != 4 && !is.null(body_redactor)) {
      body_redactor$flush(body_content_type(req, headers))
    }

    if (info && type == 0) {
      verbose_info("*  ", msg)
    } else if (header_resp && type == 1) {
      verbose_header("<- ", msg)
    } else if (header_req && type == 2) {
      to_redact <- which_redacted(headers)
      verbose_header("-> ", msg, secrets == "redact", to_redact = to_redact)
    } else if (body_resp && type == 3) {
      # handled in handle_resp()
    } else if (body_req && type == 4) {
      if (secrets == "redact" && has_secrets(req$body$data)) {
        # Buffer the body and print it redacted once fully sent, so that
        # secrets split across chunks are still found
        if (is.null(body_redactor)) {
          body_redactor <<- new_body_redactor(req$body$data)
        }
        body_redactor$add(msg)
      } else {
        verbose_body(">> ", msg, headers$`content-type`)
      }
    }
  }
  req <- req_options(req, debugfunction = debug, verbose = TRUE)
  req <- req_policies(req, show_body = body_resp)
  req
}

# helpers -----------------------------------------------------------------

verbose_info <- function(prefix, x) {
  x <- readBin(x, character())
  lines <- unlist(strsplit(x, "\r?\n", useBytes = TRUE))

  cli::cat_line(prefix, lines)
}

verbose_header <- function(prefix, x, redact = TRUE, to_redact = NULL) {
  x <- readBin(x, character())
  lines <- unlist(strsplit(x, "\r?\n", useBytes = TRUE))

  for (line in lines) {
    if (grepl("^[-a-zA-z0-9]+:", line)) {
      headers <- as_headers(line, to_redact)
      header <- headers_flatten(headers, redact)
      cli::cat_line(
        prefix,
        cli::style_bold(names(header)),
        ": ",
        format(header[[1]])
      )
    } else {
      cli::cat_line(prefix, line)
    }
  }
}

verbose_body <- function(prefix, x, content_type) {
  show_body(
    x,
    content_type,
    prefix = prefix,
    pretty_json = getOption("httr2_pretty_json", TRUE)
  )
}

# curl sets the Content-Type for form and multipart bodies implicitly, so
# it's not always present in the request headers
body_content_type <- function(req, headers) {
  headers$`content-type` %||%
    req$body$content_type %||%
    switch(
      req_get_body_type(req),
      form = "application/x-www-form-urlencoded",
      multipart = "multipart/form-data",
    )
}

new_body_redactor <- function(data) {
  needles <- body_secret_needles(data)
  buffer <- raw()

  list(
    add = function(msg) {
      buffer <<- c(buffer, msg)
    },
    flush = function(content_type) {
      if (length(buffer) == 0) {
        return()
      }
      redacted <- redact_secrets(buffer, needles)
      if (is.null(redacted)) {
        # Binary body that can't be searched; suppress it entirely
        cli::cat_line(">> ", "<body redacted because it contains secrets>")
      } else {
        verbose_body(">> ", redacted, content_type)
      }
      buffer <<- raw()
    }
  )
}

redact_secrets <- function(x, needles) {
  x <- tryCatch(rawToChar(x), error = function(e) NULL)
  if (is.null(x)) {
    return(NULL)
  }
  for (needle in needles) {
    x <- gsub(needle, "<REDACTED>", x, fixed = TRUE, useBytes = TRUE)
  }
  charToRaw(x)
}

# The forms a secret can take on the wire: raw, URL-encoded (form bodies),
# and JSON-escaped (JSON bodies)
secret_encodings <- function(value) {
  json <- as.character(jsonlite::toJSON(value, auto_unbox = TRUE))
  json <- substr(json, 2, nchar(json) - 1) # strip surrounding quotes
  c(value, curl::curl_escape(value), json)
}

body_secret_values <- function(data) {
  if (is_secret(data)) {
    secret_reveal(data)
  } else if (is.list(data)) {
    unlist(lapply(data, body_secret_values), use.names = FALSE)
  }
}

body_secret_needles <- function(data) {
  values <- body_secret_values(data)
  values <- values[nzchar(values)]
  needles <- unique(enc2utf8(unlist(
    lapply(values, secret_encodings),
    use.names = FALSE
  )))
  # Redact longer needles first so they win over nested shorter ones
  needles[order(-nchar(needles, type = "bytes"))]
}

# Testing helpers -------------------------------------------------------------

req_verbose_test <- function(req) {
  # Reset all headers that otherwise might vary
  req <- req_headers(
    req,
    `Accept-Encoding` = "",
    Accept = "",
    Host = "http://example.com",
    `User-Agent` = ""
  )
  req <- req_options(req, forbid_reuse = TRUE)
  req
}

transform_verbose_response <- function(lines) {
  lines <- gsub(example_url(), "<webfakes>/", lines, fixed = TRUE)
  lines <- lines[!grepl("^<- (Date|ETag|Content-Length):", lines)]
  # Connection-lifecycle notes appear non-deterministically depending on timing
  lines <- lines[!grepl("\\*  (Closing|shutting down) connection", lines)]
  lines
}
