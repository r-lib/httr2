# Translate a httr2 request to a curl command

Convert a httr2 request object to an approximate curl command line call.
This is useful for debugging, for sharing a request with someone who
doesn't use R, or for handing off to another tool.

## Usage

``` r
httr2_translate(
  req,
  secrets = c("redact", "reveal"),
  obfuscated = deprecated()
)
```

## Arguments

- req:

  A httr2 [request](https://httr2.r-lib.org/dev/reference/request.md)
  object.

- secrets:

  What to do with secrets (e.g.
  [`obfuscated()`](https://httr2.r-lib.org/dev/reference/obfuscate.md)
  values) that can be present in JSON, form, and multipart bodies?

  - `"remove"` (the default) replaces them with `NULL`.

  - `"redact"` replaces them with `<REDACTED>`.

  - `"reveal"` reveals them.

- obfuscated:

  **\[deprecated\]** Use `secrets` instead.

## Value

A string containing the curl command.

## See also

[`curl_translate()`](https://httr2.r-lib.org/dev/reference/curl_translate.md)
to translate in the other direction.

## Examples

``` r
# Basic GET request
request("https://httpbin.org/get") |>
  httr2_translate()
#> curl https://httpbin.org/get \
#>   --location \
#>   --user-agent 'httr2/1.3.0.9000 r-curl/8.1.0 libcurl/8.18.0'

# POST with JSON body
request("https://httpbin.org/post") |>
  req_body_json(list(name = "value")) |>
  httr2_translate()
#> curl https://httpbin.org/post \
#>   --header 'Content-Type: application/json' \
#>   --location \
#>   --user-agent 'httr2/1.3.0.9000 r-curl/8.1.0 libcurl/8.18.0' \
#>   --data '{"name":"value"}'

# Secrets are redacted by default, but can be revealed
request("https://example.com") |>
  req_headers_redacted(Authorization = "secret") |>
  httr2_translate(secrets = "reveal")
#> curl https://example.com \
#>   --header 'Authorization: secret' \
#>   --location \
#>   --user-agent 'httr2/1.3.0.9000 r-curl/8.1.0 libcurl/8.18.0'
```
