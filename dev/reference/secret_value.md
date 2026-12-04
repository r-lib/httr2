# Safely include secrets in a request

These functions create *secrets*: recipes for obtaining a credential
that httr2 resolves only when the request is performed. Secrets are
redacted wherever httr2 displays them (e.g. in
[`print()`](https://rdrr.io/r/base/print.html),
[`req_dry_run()`](https://httr2.r-lib.org/dev/reference/req_dry_run.md),
and
[`req_verbose()`](https://httr2.r-lib.org/dev/reference/req_verbose.md)),
so they can't leak into console output or log files.

There are four ways to store secrets:

- Use `secret_envvar()` to retrieve the value of an environment
  variable.

- Use a zero-argument function to retrieve credentials stored other
  ways, e.g. `\() keyring::key_get("example")`. Avoid `\() value` as
  that will be serialized; instead use `secret_value()` described next.

- Use `secret_value()` if you already have a value. It's better to
  retrieve values dynamically, but `secret_value()` is better than
  embedding the value directly in the request and it can never be
  written to disk (since it is embedded in a weak ref).

- Use
  [`obfuscated()`](https://httr2.r-lib.org/dev/reference/obfuscate.md)
  for mildly secret values that must be embedded in package code, like
  OAuth client secrets. See
  [`obfuscate()`](https://httr2.r-lib.org/dev/reference/obfuscate.md);
  the options above are generally better.

Secrets can be used in
[`req_headers()`](https://httr2.r-lib.org/dev/reference/req_headers.md),
[`req_auth_basic()`](https://httr2.r-lib.org/dev/reference/req_auth_basic.md),
[`req_auth_bearer_token()`](https://httr2.r-lib.org/dev/reference/req_auth_bearer_token.md),
[`req_auth_aws_v4()`](https://httr2.r-lib.org/dev/reference/req_auth_aws_v4.md),
[`oauth_client()`](https://httr2.r-lib.org/dev/reference/oauth_client.md),
and in the bodies of
[`req_body_json()`](https://httr2.r-lib.org/dev/reference/req_body.md),
[`req_body_form()`](https://httr2.r-lib.org/dev/reference/req_body.md),
and
[`req_body_multipart()`](https://httr2.r-lib.org/dev/reference/req_body.md).

## Usage

``` r
secret_value(x)

secret_envvar(name)
```

## Arguments

- x:

  A string to store.

- name:

  The name of an environment variable.

## See also

[Managing secrets](https://httr2.r-lib.org/articles/secrets.html) for a
full overview of working with secrets.

## Examples

``` r
# In real life, set the env var in your .Renviron, not with Sys.setenv()
Sys.setenv(HTTR2_EXAMPLE_TOKEN = "token123")

# Read the token from an env var at perform time:
request("http://example.com") |>
  req_auth_bearer_token(secret_envvar("HTTR2_EXAMPLE_TOKEN")) |>
  req_dry_run()
#> GET / HTTP/1.1
#> accept: */*
#> accept-encoding: deflate, gzip, br, zstd
#> authorization: <REDACTED>
#> host: example.com
#> user-agent: httr2/1.3.0.9000 r-curl/8.1.0 libcurl/8.18.0
#> 

Sys.unsetenv("HTTR2_EXAMPLE_TOKEN")
```
