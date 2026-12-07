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
#> x-origin-cache: HIT
#> last-modified: Mon, 07 Dec 2026 14:56:37 GMT
#> access-control-allow-origin: *
#> etag: W/"6b16c925-4c24"
#> expires: Mon, 07 Dec 2026 21:55:22 GMT
#> cache-control: max-age=600
#> content-encoding: gzip
#> x-proxy-cache: HIT
#> x-github-request-id: 136A:8B511:31EF9:38A75:6B1728FF
#> x-github-edge-region: westus3
#> accept-ranges: bytes
#> date: Mon, 07 Dec 2026 21:45:55 GMT
#> via: 1.1 varnish
#> age: 19
#> x-served-by: cache-pao-kpao1770061-PAO
#> x-cache: HIT
#> x-cache-hits: 4
#> x-timer: S1796679956.802368,VS0,VE1
#> vary: Accept-Encoding
#> x-fastly-request-id: 087918b61750c89ac3296829709b9206ca95004d
#> content-length: 4860
resp |> resp_headers("x-")
#> <httr2_headers>
#> x-origin-cache: HIT
#> x-proxy-cache: HIT
#> x-github-request-id: 136A:8B511:31EF9:38A75:6B1728FF
#> x-github-edge-region: westus3
#> x-served-by: cache-pao-kpao1770061-PAO
#> x-cache: HIT
#> x-cache-hits: 4
#> x-timer: S1796679956.802368,VS0,VE1
#> x-fastly-request-id: 087918b61750c89ac3296829709b9206ca95004d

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
