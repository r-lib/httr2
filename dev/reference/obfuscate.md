# Obfuscate mildly secret information

Use `obfuscate("value")` to generate a call to `obfuscated()`, which
will unobfuscate the value at the last possible moment. Obfuscated
values only work in limited locations:

- Header values in
  [`req_headers()`](https://httr2.r-lib.org/dev/reference/req_headers.md)

- The `password` argument to
  [`req_auth_basic()`](https://httr2.r-lib.org/dev/reference/req_auth_basic.md)
  and the `token` argument to
  [`req_auth_bearer_token()`](https://httr2.r-lib.org/dev/reference/req_auth_bearer_token.md)

- The `secret` argument to
  [`oauth_client()`](https://httr2.r-lib.org/dev/reference/oauth_client.md)

- Elements of the `data` argument to
  [`req_body_form()`](https://httr2.r-lib.org/dev/reference/req_body.md),
  [`req_body_json()`](https://httr2.r-lib.org/dev/reference/req_body.md),
  and
  [`req_body_multipart()`](https://httr2.r-lib.org/dev/reference/req_body.md).

Working together this pair of functions provides a way to obfuscate
mildly confidential information, like OAuth client secrets. The secret
can not be revealed from your inspecting source code, but a skilled R
programmer could figure it out with some effort. The main goal is to
protect against scraping; there's no way for an automated tool to grab
your obfuscated secrets.

## Usage

``` r
obfuscate(x)

obfuscated(x)
```

## Arguments

- x:

  A string to `obfuscate`, or mark as `obfuscated`.

## Value

`obfuscate()` prints the `obfuscated()` call to include in your code.
`obfuscated()` returns an S3 class marking the string as obfuscated so
it can be unobfuscated when needed.

## See also

[Managing secrets](https://httr2.r-lib.org/articles/secrets.html) for
other (generally better) ways to manage secrets.

## Examples

``` r
obfuscate("good morning")
#> obfuscated("BdzbzswiQzPaPg6Q9agG0sKK6YJJedx-wkGCBA")

# Every time you obfuscate you'll get a different value because it
# includes 16 bytes of random data which protects against certain types of
# brute force attack
obfuscate("good morning")
#> obfuscated("ocP70QAtqDz2e91Kf3jAj6p5JSFfAgOczklepw")
```
