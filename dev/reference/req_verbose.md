# Show extra output when request is performed

`req_verbose()` uses the following prefixes to distinguish between
different components of the HTTP requests and responses:

- `* ` informative curl messages

- `->` request headers

- `>>` request body

- `<-` response headers

- `<<` response body

## Usage

``` r
req_verbose(
  req,
  header_req = TRUE,
  header_resp = TRUE,
  body_req = FALSE,
  body_resp = FALSE,
  info = FALSE,
  secrets = c("redact", "reveal"),
  redact_headers = deprecated()
)
```

## Arguments

- req:

  A httr2 [request](https://httr2.r-lib.org/dev/reference/request.md)
  object.

- header_req, header_resp:

  Show request/response headers?

- body_req, body_resp:

  Show request/response bodies? When the response body is compressed,
  this will show the number of bytes received in each "chunk".

- info:

  Show informational text from curl? This is mainly useful for debugging
  https and auth problems, so is disabled by default.

- secrets:

  What to do with
  [secrets](https://httr2.r-lib.org/dev/reference/secret_value.md) in
  headers and the request body?

  - `"redact"` (the default) replaces them with `<REDACTED>`. Secret
    values in the request body are matched in their raw, URL-encoded,
    and JSON-escaped forms, so the rest of the body is shown exactly as
    sent.

  - `"reveal"` shows their values.

- redact_headers:

  **\[deprecated\]** Use `secrets` instead.

## Value

A modified HTTP
[request](https://httr2.r-lib.org/dev/reference/request.md).

## See also

[`req_perform()`](https://httr2.r-lib.org/dev/reference/req_perform.md)
which exposes a limited subset of these options through the `verbosity`
argument and
[`with_verbosity()`](https://httr2.r-lib.org/dev/reference/with_verbosity.md)
which allows you to control the verbosity of requests deeper within the
call stack.

## Examples

``` r
# Use `req_verbose()` to see the headers that are sent back and forth when
# making a request
resp <- request("https://httr2.r-lib.org") |>
  req_verbose() |>
  req_perform()
#> -> GET / HTTP/2
#> -> Host: httr2.r-lib.org
#> -> User-Agent: httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0
#> -> Accept: */*
#> -> Accept-Encoding: deflate, gzip, br, zstd
#> -> 
#> <- HTTP/2 200 
#> <- server: GitHub.com
#> <- content-type: text/html; charset=utf-8
#> <- last-modified: Mon, 07 Dec 2026 14:19:14 GMT
#> <- access-control-allow-origin: *
#> <- etag: W/"6b16c062-4c24"
#> <- expires: Mon, 07 Dec 2026 15:05:33 GMT
#> <- cache-control: max-age=600
#> <- content-encoding: gzip
#> <- x-proxy-cache: MISS
#> <- x-github-request-id: CECE:188CEA:17D5:19E1:6B16C8E5
#> <- x-github-edge-region: westus3
#> <- accept-ranges: bytes
#> <- date: Mon, 07 Dec 2026 14:55:46 GMT
#> <- via: 1.1 varnish
#> <- age: 12
#> <- x-served-by: cache-hhr-khhr2060050-HHR
#> <- x-cache: HIT
#> <- x-cache-hits: 1
#> <- x-timer: S1796655346.048627,VS0,VE1
#> <- vary: Accept-Encoding
#> <- x-fastly-request-id: 6f393e283e2731916fd3807b3ad5998df491e1f3
#> <- content-length: 4860
#> <- 

# Or use one of the convenient shortcuts:
resp <- request("https://httr2.r-lib.org") |>
  req_perform(verbosity = 1)
#> -> GET / HTTP/2
#> -> Host: httr2.r-lib.org
#> -> User-Agent: httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0
#> -> Accept: */*
#> -> Accept-Encoding: deflate, gzip, br, zstd
#> -> 
#> <- HTTP/2 200 
#> <- server: GitHub.com
#> <- content-type: text/html; charset=utf-8
#> <- last-modified: Mon, 07 Dec 2026 14:19:14 GMT
#> <- access-control-allow-origin: *
#> <- etag: W/"6b16c062-4c24"
#> <- expires: Mon, 07 Dec 2026 15:05:33 GMT
#> <- cache-control: max-age=600
#> <- content-encoding: gzip
#> <- x-proxy-cache: MISS
#> <- x-github-request-id: CECE:188CEA:17D5:19E1:6B16C8E5
#> <- x-github-edge-region: westus3
#> <- accept-ranges: bytes
#> <- date: Mon, 07 Dec 2026 14:55:46 GMT
#> <- via: 1.1 varnish
#> <- age: 12
#> <- x-served-by: cache-hhr-khhr2060050-HHR
#> <- x-cache: HIT
#> <- x-cache-hits: 2
#> <- x-timer: S1796655346.065197,VS0,VE0
#> <- vary: Accept-Encoding
#> <- x-fastly-request-id: af94be502c9887e9b42888eb65a03f87dd4cadb1
#> <- content-length: 4860
#> <- 
```
