# Extract headers from a response

- `resp_headers()` retrieves a list of all headers.

- `resp_header()` retrieves a single header.

- `resp_header_exists()` checks if a header is present.

## Usage

``` r
resp_headers(resp, filter = NULL)

resp_header(resp, header, default = NULL)

resp_header_exists(resp, header)
```

## Arguments

- resp:

  A httr2 [response](https://httr2.r-lib.org/dev/reference/response.md)
  object, created by
  [`req_perform()`](https://httr2.r-lib.org/dev/reference/req_perform.md).

- filter:

  A regular expression used to filter the header names. `NULL`, the
  default, returns all headers.

- header:

  Header name (case insensitive).

- default:

  Default value to use if header doesn't exist.

## Value

- `resp_headers()` returns a list.

- `resp_header()` returns a string if the header exists and `NULL`
  otherwise.

- `resp_header_exists()` returns `TRUE` or `FALSE`.

## Examples

``` r
resp <- request("https://httr2.r-lib.org") |> req_perform()
resp |> resp_headers()
#> <httr2_headers>
#> server: GitHub.com
#> content-type: text/html; charset=utf-8
#> last-modified: Tue, 29 Dec 2026 14:15:56 GMT
#> access-control-allow-origin: *
#> etag: W/"6b33c09c-4c24"
#> expires: Wed, 30 Dec 2026 14:47:44 GMT
#> cache-control: max-age=600
#> content-encoding: gzip
#> x-proxy-cache: REVALIDATED
#> x-github-request-id: 1804:1DCEC9:FB0D0:11CC7F:6B3519F8
#> x-github-edge-region: westus3
#> accept-ranges: bytes
#> date: Wed, 30 Dec 2026 14:49:47 GMT
#> via: 1.1 varnish
#> age: 18
#> x-served-by: cache-sjc1000136-SJC
#> x-cache: HIT
#> x-cache-hits: 4
#> x-timer: S1798642188.581876,VS0,VE0
#> vary: Accept-Encoding
#> x-fastly-request-id: 95783c4b4265252b2cfd7dd7c6ce92edef64935c
#> content-length: 4860
resp |> resp_headers("x-")
#> <httr2_headers>
#> x-proxy-cache: REVALIDATED
#> x-github-request-id: 1804:1DCEC9:FB0D0:11CC7F:6B3519F8
#> x-github-edge-region: westus3
#> x-served-by: cache-sjc1000136-SJC
#> x-cache: HIT
#> x-cache-hits: 4
#> x-timer: S1798642188.581876,VS0,VE0
#> x-fastly-request-id: 95783c4b4265252b2cfd7dd7c6ce92edef64935c

resp |> resp_header_exists("server")
#> [1] TRUE
resp |> resp_header("server")
#> [1] "GitHub.com"
# Headers are case insensitive
resp |> resp_header("SERVER")
#> [1] "GitHub.com"

# Returns NULL if header doesn't exist
resp |> resp_header("this-header-doesnt-exist")
#> NULL
```
