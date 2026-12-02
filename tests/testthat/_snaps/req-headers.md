# bad inputs get clear error

    Code
      req_headers(req, fun = mtcars)
    Condition
      Error in `req_headers()`:
      ! All elements of `...` must be either an atomic vector, a secret, or NULL.
    Code
      req_headers(req, 1)
    Condition
      Error in `req_headers()`:
      ! All components of `...` must be named.

# dropped secret headers are dropped, redacted, or error

    Code
      req_get_headers(req2, "reveal")
    Condition
      Error in `secret_reveal()`:
      ! A `secret_value()` is no longer available.
      i Secret values are removed when a request is saved; re-create it.

# req_get_headers() deprecates redacted and 'drop'

    Code
      . <- req_get_headers(req, redacted = "redact")
    Condition
      Warning:
      The `redacted` argument of `req_get_headers()` is deprecated as of httr2 1.4.0.
      i Please use the `secrets` argument instead.
    Code
      . <- req_get_headers(req, "drop")
    Condition
      Warning:
      req_get_headers(secrets = "drop") was deprecated in httr2 1.4.0.
      i Please use req_get_headers(secrets = "remove") instead.

# is case insensitive

    Code
      req
    Output
      <httr2_request>
      GET http://example.com
      Headers:
      * a: <REDACTED>
      Body: empty

# checks input types

    Code
      req_headers(req, a = 1L, b = 2L, .redact = 1L)
    Condition
      Error in `req_headers()`:
      ! `.redact` must be a character vector or `NULL`, not the number 1.

# secret headers display redacted

    Code
      req
    Output
      <httr2_request>
      GET http://example.com
      Headers:
      * a: <REDACTED (env: SECRET_HEADER_TEST)>
      * b: <REDACTED>
      * c: <REDACTED (on-demand)>
      * d: <REDACTED (obfuscated)>
      Body: empty

