as_headers <- function(x, redact = character(), error_call = caller_env()) {
  if (is.list(x)) {
    new_headers(x, redact = redact, error_call = error_call)
  } else if (is.character(x) || is.raw(x)) {
    parsed <- curl::parse_headers(x)
    valid <- parsed[grepl(":", parsed, fixed = TRUE)]
    halves <- parse_in_half(valid, ":")

    headers <- set_names(trimws(halves$right), halves$left)
    new_headers(
      as.list(headers),
      redact = redact,
      error_call = error_call
    )
  } else {
    cli::cli_abort(
      "{.arg headers} must be a list, character vector, or raw.",
      call = error_call
    )
  }
}

new_headers <- function(x, redact = character(), error_call = caller_env()) {
  if (!is_list(x)) {
    cli::cli_abort("{.arg x} must be a list.", call = error_call)
  }
  if (length(x) > 0 && !is_named(x)) {
    cli::cli_abort("All elements of {.arg x} must be named.", call = error_call)
  }
  for (i in seq_along(x)) {
    if (!is.atomic(x[[i]]) && !is_secret(x[[i]])) {
      cli::cli_abort(
        c(
          "Each element of {.arg x} must be an atomic vector or a secret.",
          i = "{.arg x[[{i}]]} is {obj_type_friendly(x[[i]])}."
        ),
        call = error_call
      )
    }
  }

  # Collapse repeated headers into a single comma-separated string
  # https://datatracker.ietf.org/doc/html/rfc7230#section-3.2.2
  collapse <- map_lgl(x, is.atomic) & !is_redacted(x)
  x[collapse] <- lapply(x[collapse], paste, collapse = ",")

  needs_redact <- !is_redacted(x) & (tolower(names(x)) %in% tolower(redact))
  x[needs_redact] <- lapply(x[needs_redact], new_secret_value)

  structure(x, class = "httr2_headers")
}

#' @export
print.httr2_headers <- function(x, ..., redact = TRUE) {
  cli::cat_line(cli::format_inline("{.cls {class(x)}}"))
  show_headers(x, redact = redact)
  invisible(x)
}

show_headers <- function(x, redact = TRUE) {
  if (length(x) > 0) {
    vals <- lapply(headers_flatten(x, redact), format)
    cli::cat_line(cli::style_bold(names(x)), ": ", vals)
  }
}

#' @export
str.httr2_headers <- function(object, ..., nest.lev = 0, no.list = FALSE) {
  object <- unclass(headers_flatten(object))
  str_leading_space(nest.lev)
  cat("<httr2_headers>\n")
  utils::str(object, ..., nest.lev = nest.lev, no.list = TRUE)
}

#' @export
`[.httr2_headers` <- function(x, i, ...) {
  if (is.character(i)) {
    i <- match(tolower(i), tolower(names(x)))
  }

  new_headers(NextMethod())
}

#' @export
`[[.httr2_headers` <- function(x, i) {
  if (is.character(i)) {
    i <- match(tolower(i), tolower(names(x)))
  }
  NextMethod()
}

#' @export
"$.httr2_headers" <- function(x, name) {
  i <- match(tolower(name), tolower(names(x)))
  x[[i]]
}

is_redacted <- function(x) {
  map_lgl(x, is_secret)
}
is_redacted_empty <- function(x) {
  map_lgl(x, is_secret_dropped)
}

which_redacted <- function(x) {
  names(x)[is_redacted(x)]
}

# Resolve secrets in a headers object (whose other values are already flat
# strings, see `new_headers()`) into a list suitable either for display (if
# redacted) or passing to curl (if not redacted).
headers_flatten <- function(x, redact = TRUE) {
  is_redacted <- is_redacted(x)
  out <- unclass(x)

  if (redact) {
    out[is_redacted] <- lapply(x[is_redacted], function(x) {
      redacted_sentinel(secret_format(x))
    })
  } else {
    out[is_redacted] <- lapply(x[is_redacted], function(x) {
      if (!is_secret_dropped(x)) secret_reveal(x)
    })
    # need to strip serialized secret_values that now yield NULL
    out <- compact(out)
  }

  out
}

# Resolve all secrets (apart from `secret_value()`s, which are already as
# resolved as they can be) so that this happens once per perform. Idempotent.
headers_resolve <- function(req) {
  req$headers[] <- lapply(req$headers, function(x) {
    if (is_secret(x) && !is_secret_value(x)) {
      new_secret_value(secret_reveal(x))
    } else {
      x
    }
  })
  req
}
