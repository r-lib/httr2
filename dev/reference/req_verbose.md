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
#> -> User-Agent: httr2/1.3.0.9000 r-curl/8.1.0 libcurl/8.18.0
#> -> Accept: */*
#> -> Accept-Encoding: deflate, gzip, br, zstd
#> -> 
#> <- HTTP/2 200 
#> <- server: GitHub.com
#> <- content-type: text/html; charset=utf-8
#> <- last-modified: Fri, 04 Dec 2026 20:16:40 GMT
#> <- access-control-allow-origin: *
#> <- etag: W/"6b131fa8-4c24"
#> <- expires: Fri, 04 Dec 2026 20:36:56 GMT
#> <- cache-control: max-age=600
#> <- content-encoding: gzip
#> <- x-proxy-cache: MISS
#> <- x-github-request-id: 670C:2FFBC6:1DD476:24437D:6B13220F
#> <- x-github-edge-region: iad
#> <- accept-ranges: bytes
#> <- date: Fri, 04 Dec 2026 20:27:10 GMT
#> <- via: 1.1 varnish
#> <- age: 14
#> <- x-served-by: cache-dfw-kdfw8210144-DFW
#> <- x-cache: HIT
#> <- x-cache-hits: 1
#> <- x-timer: S1796416030.168764,VS0,VE2
#> <- vary: Accept-Encoding
#> <- x-fastly-request-id: cbb420cfe87d888a5a4f9cfbb7687cdc02bf03f6
#> <- content-length: 4860
#> <- 

# Or use one of the convenient shortcuts:
resp <- request("https://httr2.r-lib.org") |>
  req_perform(verbosity = 1)
#> -> GET / HTTP/2
#> -> Host: httr2.r-lib.org
#> -> User-Agent: httr2/1.3.0.9000 r-curl/8.1.0 libcurl/8.18.0
#> -> Accept: */*
#> -> Accept-Encoding: deflate, gzip, br, zstd
#> -> 
#> <- HTTP/2 200 
#> <- server: GitHub.com
#> <- content-type: text/html; charset=utf-8
#> <- last-modified: Fri, 04 Dec 2026 20:16:40 GMT
#> <- access-control-allow-origin: *
#> <- etag: W/"6b131fa8-4c24"
#> <- expires: Fri, 04 Dec 2026 20:36:56 GMT
#> <- cache-control: max-age=600
#> <- content-encoding: gzip
#> <- x-proxy-cache: MISS
#> <- x-github-request-id: 670C:2FFBC6:1DD476:24437D:6B13220F
#> <- x-github-edge-region: iad
#> <- accept-ranges: bytes
#> <- date: Fri, 04 Dec 2026 20:27:10 GMT
#> <- via: 1.1 varnish
#> <- age: 14
#> <- x-served-by: cache-dfw-kdfw8210144-DFW
#> <- x-cache: HIT
#> <- x-cache-hits: 2
#> <- x-timer: S1796416030.186488,VS0,VE0
#> <- vary: Accept-Encoding
#> <- x-fastly-request-id: 67e42e6fabd0a3ec9c120af1d90c886d89b91f64
#> <- content-length: 4860
#> <- 
```
