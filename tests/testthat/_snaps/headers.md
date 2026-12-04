# as_headers errors on invalid types

    Code
      as_headers(1)
    Condition
      Error:
      ! `headers` must be a list, character vector, or raw.

# has nice print method

    Code
      as_headers(c("X:1", "Y: 2", "Z:"))
    Output
      <httr2_headers>
      X: 1
      Y: 2
      Z: 
    Code
      as_headers(list())
    Output
      <httr2_headers>

# print and str redact headers

    Code
      print(x)
    Output
      <httr2_headers>
      x: <REDACTED>
      y: 2
    Code
      str(x)
    Output
      <httr2_headers>
       $ x: <REDACTED>
       $ y: chr "2"

# print can reveal secrets

    Code
      print(x, secrets = "reveal")
    Output
      <httr2_headers>
      x: 1
      y: 2

# print(redact =) is deprecated

    Code
      . <- capture.output(print(x, redact = FALSE))
    Condition
      Warning:
      The `redact` argument of `print.httr2_headers()` is deprecated as of httr2 1.4.0.
      i Please use the `secrets` argument instead.

# new_headers checks inputs

    Code
      new_headers(1)
    Condition
      Error:
      ! `x` must be a list.
    Code
      new_headers(list(1))
    Condition
      Error:
      ! All elements of `x` must be named.
    Code
      new_headers(list(x = mtcars))
    Condition
      Error:
      ! Each element of `x` must be an atomic vector or a secret.
      i `x[[1]]` is a <data.frame> object.

# redacted values can't be serialized

    Code
      headers_flatten(loaded, FALSE)
    Condition
      Error in `secret_reveal()`:
      ! A `secret_value()` is no longer available.
      i Secret values are removed when a request is saved; re-create it.

# serialized redacted value errors on perform

    Code
      req_perform(req)
    Condition
      Error in `secret_reveal()`:
      ! A `secret_value()` is no longer available.
      i Secret values are removed when a request is saved; re-create it.

