# Managing secrets

Almost every API requires you to identify yourself with a credential: an
API key, a token, or a password. These secrets need to be available to
your code, but they must not leak to anyone else. This article starts by
showing you how secrets can accidentally leak and introduces httr2’s
secrets system. It then walks through the different kinds of secrets you
use in your own code, and concludes with tools for package developers.

``` r

library(httr2)
```

## How secrets leak

There are three main ways that credentials escape:

1.  **Code.** If you paste a key into a script, it ends up in your git
    history, and if you type it into the console, it ends up in your
    `.Rhistory`.

2.  **Output.** httr2 requests print their headers and bodies (via
    [`print()`](https://rdrr.io/r/base/print.html),
    [`req_dry_run()`](https://httr2.r-lib.org/dev/reference/req_dry_run.md),
    and
    [`req_verbose()`](https://httr2.r-lib.org/dev/reference/req_verbose.md)),
    so a credential embedded in a request can end up in log files,
    rendered documents, and bug reports.

3.  **Saved objects.** Responses, errors, and
    [`last_request()`](https://httr2.r-lib.org/dev/reference/last_response.md)
    all carry the full request, so credentials can reach disk whenever
    those objects are saved, whether explicitly
    (e.g. [`saveRDS()`](https://rdrr.io/r/base/readRDS.html)) or
    implicitly (e.g. knitr caching or targets). This is the sneakiest
    leak, and it’s the main motivation for the approach described in the
    next section.

## On-demand secrets

We avoid leaks with a single idea: instead of giving httr2 the secret
itself, we give it a recipe to obtain the secret. httr2 resolves the
recipe only when the request is performed, and redacts it everywhere
else:

``` r

req <- request("https://example.com") |>
  req_auth_bearer_token(secret_envvar("EXAMPLE_TOKEN")) |>
  req_body_json(list(value = secret_value("abc")))

req
#> <httr2_request>
#> POST https://example.com
#> Headers:
#> * Authorization: <REDACTED (env: EXAMPLE_TOKEN)>
#> Body: JSON data
req |> req_dry_run()
#> POST / HTTP/1.1
#> accept: */*
#> accept-encoding: deflate, gzip, br, zstd
#> authorization: <REDACTED>
#> content-length: 22
#> content-type: application/json
#> host: example.com
#> user-agent: httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0
#> 
#> {
#>   "value": "<REDACTED>"
#> }
req |> httr2_translate()
#> curl https://example.com \
#>   --header 'Authorization: <REDACTED>' \
#>   --header 'Content-Type: application/json' \
#>   --location \
#>   --user-agent 'httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0' \
#>   --data '{"value":"<REDACTED>"}'
```

Sometimes you need to check the actual values.
[`req_dry_run()`](https://httr2.r-lib.org/dev/reference/req_dry_run.md)
and
[`httr2_translate()`](https://httr2.r-lib.org/dev/reference/httr2_translate.md),
as well as
[`req_get_headers()`](https://httr2.r-lib.org/dev/reference/req_get_headers.md)
and
[`req_get_body()`](https://httr2.r-lib.org/dev/reference/req_get_body_type.md)
(not shown), all have a `secrets` argument that lets you reveal the
values:

``` r

req |> req_dry_run(secrets = "reveal")
#> POST / HTTP/1.1
#> accept: */*
#> accept-encoding: deflate, gzip, br, zstd
#> authorization: Bearer token123
#> content-length: 15
#> content-type: application/json
#> host: example.com
#> user-agent: httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0
#> 
#> {
#>   "value": "abc"
#> }

req |> httr2_translate(secrets = "reveal")
#> curl https://example.com \
#>   --header 'Authorization: Bearer token123' \
#>   --header 'Content-Type: application/json' \
#>   --location \
#>   --user-agent 'httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0' \
#>   --data '{"value":"abc"}'
```

### Where you can use them

You can use secrets in the most common places that credentials are
needed:

| Place | Secrets supported |
|----|:--:|
| [`oauth_client()`](https://httr2.r-lib.org/dev/reference/oauth_client.md) secret | ✅ |
| [`req_auth_aws_v4()`](https://httr2.r-lib.org/dev/reference/req_auth_aws_v4.md) credentials | ✅ |
| [`req_auth_basic()`](https://httr2.r-lib.org/dev/reference/req_auth_basic.md) password | ✅ |
| [`req_auth_bearer_token()`](https://httr2.r-lib.org/dev/reference/req_auth_bearer_token.md) | ✅ |
| [`req_body_json()`](https://httr2.r-lib.org/dev/reference/req_body.md) | ✅ |
| [`req_body_multipart()`](https://httr2.r-lib.org/dev/reference/req_body.md) | ✅ |
| [`req_body_form()`](https://httr2.r-lib.org/dev/reference/req_body.md) | ✅ |
| [`req_cookies_set()`](https://httr2.r-lib.org/dev/reference/req_cookie_preserve.md) | ❌ |
| [`req_headers()`](https://httr2.r-lib.org/dev/reference/req_headers.md) | ✅ |
| [`req_options()`](https://httr2.r-lib.org/dev/reference/req_options.md) | ❌ |
| [`req_proxy()`](https://httr2.r-lib.org/dev/reference/req_proxy.md) credentials | ❌ |
| [`req_url_query()`](https://httr2.r-lib.org/dev/reference/req_url.md) | ❌ |

### Secret functions

There are two ways to specify an on-demand secret.
[`secret_envvar()`](https://httr2.r-lib.org/dev/reference/secret_value.md)
takes the name of an environment variable and reads its value at perform
time:

``` r

request("https://example.com") |>
  req_headers(`X-API-Key` = secret_envvar("EXAMPLE_TOKEN"))
#> <httr2_request>
#> GET https://example.com
#> Headers:
#> * X-API-Key: <REDACTED (env: EXAMPLE_TOKEN)>
#> Body: empty
```

For secrets stored in other places, use a zero-argument function. This
makes it easy to plug in other credential stores, like keyring, askpass,
or a secret manager’s CLI:

``` r

request("https://example.com") |>
  req_headers(`X-API-Key` = \() keyring::key_get("example"))
#> <httr2_request>
#> GET https://example.com
#> Headers:
#> * X-API-Key: <REDACTED (on-demand)>
#> Body: empty
```

Avoid functions like `\() value` that just return a value you already
have. The function captures `value` in its environment, so the secret
will be serialized along with the request. Instead, use
[`secret_value()`](https://httr2.r-lib.org/dev/reference/secret_value.md),
described below.

### Where to store secrets

Environment variables are the best place to start: they’re easy to set
without typing the secret into the console, and every deployment
platform supports them. For local work, put them in your user-level
`.Renviron`, which you can open with `usethis::edit_r_environ()`. For
deployed code, use your platform’s secret store, like GitHub Actions
secrets or Posit Connect environment variables.

Be very careful with project-level `.Renviron` files. Because they live
alongside your code, it’s easy to accidentally commit them to git,
include them in a deployment bundle, or expose them to tools that read
the files in your project, like AI coding assistants. If you do use one,
make sure it’s ignored with `usethis::use_git_ignore(".Renviron")`.

On your own computer, you can instead use your operating system’s
credential store (e.g. macOS Keychain or Windows Credential Manager) via
the [keyring](https://keyring.r-lib.org) package. The main advantage is
that the secret never lives in a plain-text file, so it can’t leak via
git, backups, screen sharing, or a tool that indexes your files. It’s
not, however, a defense against malicious code: anything running as you
can call `keyring::key_get()` just as easily as it can read your
`.Renviron`. And the keyring is usually unavailable on CI and servers,
so you’ll still need environment variables there.

If you want to use the keyring locally while still supporting
environment variables elsewhere, write a function that checks for an
environment variable first, falling back to the keyring:

``` r

example_token <- function() {
  token <- Sys.getenv("EXAMPLE_TOKEN")
  if (token != "") token else keyring::key_get("EXAMPLE_TOKEN")
}

request("https://example.com") |>
  req_auth_bearer_token(example_token)
```

Store the value once with `keyring::key_set("EXAMPLE_TOKEN")`, which
prompts for it so that it never appears in your code or `.Rhistory`.

## Secret values

Sometimes you can’t provide a recipe, but instead either already have a
value from another tool or need to distribute a value inside a package.
That’s where
[`secret_value()`](https://httr2.r-lib.org/dev/reference/secret_value.md)
and [`obfuscated()`](https://httr2.r-lib.org/dev/reference/obfuscate.md)
come in.

### `secret_value()`

[`secret_value()`](https://httr2.r-lib.org/dev/reference/secret_value.md)
holds the value in a weak reference so that it is never written to disk:

``` r

req <- request("https://example.com") |>
  req_headers(`X-API-Key` = secret_value("token123"))
req |> req_get_headers(secrets = "reveal")
#> $`X-API-Key`
#> [1] "token123"

temp <- tempfile()
saveRDS(req, temp)

req2 <- readRDS(temp)
req2 |> req_get_headers(secrets = "reveal")
#> Error in `secret_reveal()`:
#> ! A `secret_value()` is no longer available.
#> ℹ Secret values are removed when a request is saved; re-create it.
```

### `obfuscated()`

[`obfuscated()`](https://httr2.r-lib.org/dev/reference/obfuscate.md) is
for mildly secret values that need to be distributed in package code,
like OAuth client secrets.
[`obfuscate()`](https://httr2.r-lib.org/dev/reference/obfuscate.md)
scrambles a string so that you can include it in your public source code
without making it trivially scrapable:

``` r

obfuscate("my-super-secret-token")
#> obfuscated("rPtFi6hPaS7B0dojyI9eExGbayalw1_bi-zm8ZKpn5q-SElVKA")
```

You then copy and paste the
[`obfuscated()`](https://httr2.r-lib.org/dev/reference/obfuscate.md)
call into your code. This is obfuscation, not encryption: the secret
can’t be revealed by inspecting your source code or scraped by automated
tools, but a skilled R programmer or agent can uncover it with a little
effort.

## Development secrets

If you’re developing a package that wraps an API, you’ll often end up
with multiple secrets: an API key for your tests, a token for your
examples, a password for a test account, and so on. You could manage
each of these with an environment variable, but that gets tedious fast,
since every secret needs to be set up on your machine, on your CI, and
distributed to every collaborator. Instead, httr2 provides a set of
tools that let you encrypt all of your secrets with a single key, so you
only ever need to share one thing. You can then store the encrypted
secrets directly in your public source code without worrying that others
can read them.

### Basics

1.  Create an **encryption key** with
    [`secret_make_key()`](https://httr2.r-lib.org/dev/reference/secrets.md);
    this key scrambles and descrambles secrets using symmetric
    cryptography. We recommend creating one key per package, which we’ll
    call the **package key**:

    ``` r

    secret_make_key()
    #> [1] "AWG5IgSZlyYTsC7Noj7yOg"
    ```

    (Note that
    [`secret_make_key()`](https://httr2.r-lib.org/dev/reference/secrets.md)
    uses a cryptographically secure random number generator provided by
    OpenSSL; it is not affected by R’s RNG settings, and there’s no way
    to make it reproducible.)

2.  Make the key available on your local development machine by adding a
    line to your user-level `.Renviron` (which you can easily open with
    `usethis::edit_r_environ()`):

        YOURPACKAGE_KEY=key_you_generated_with_secret_make_key

3.  After restarting R, scramble each secret with
    [`secret_encrypt()`](https://httr2.r-lib.org/dev/reference/secrets.md)
    and store the resulting text directly in the source code of your
    package. When needed, descramble it with
    [`secret_decrypt()`](https://httr2.r-lib.org/dev/reference/secrets.md).
    Both functions take the name of the environment variable holding
    your key, rather than the key itself:

    ``` r

    secret_scrambled <- secret_encrypt("secret I need to work with an API", "YOURPACKAGE_KEY")
    secret_scrambled
    #> [1] "qckqEaO_V4zRPtBeSiyig4RSAegc21HhxA9AXpnK5tchtMkBv0oOlXDdQsZGHpSHFg"
    secret_decrypt(secret_scrambled, "YOURPACKAGE_KEY")
    #> [1] "secret I need to work with an API"
    ```

    You can also encrypt whole files: use
    [`secret_encrypt_file()`](https://httr2.r-lib.org/dev/reference/secrets.md)
    to encrypt a file in place and
    [`secret_decrypt_file()`](https://httr2.r-lib.org/dev/reference/secrets.md)
    to decrypt it to a temporary location, or
    [`secret_write_rds()`](https://httr2.r-lib.org/dev/reference/secrets.md)
    and
    [`secret_read_rds()`](https://httr2.r-lib.org/dev/reference/secrets.md)
    to save and restore encrypted R objects. These are useful when a
    secret is too large or structured to store as a string, like a
    recorded API response or a token cache.

4.  Make the key available in your GitHub Actions so your automated
    tests can use it.

    1.  Add the key to your [repository
        secrets](https://docs.github.com/en/actions/reference/encrypted-secrets).

    2.  Share the key with the workflows that need it by adding a line
        to the appropriate workflow:

        ``` yaml
        env:
          YOURPACKAGE_KEY: ${{ secrets.YOURPACKAGE_KEY }}
        ```

    You can see how httr2 does it in [its GitHub
    workflow](https://github.com/r-lib/httr2/blob/master/.github/workflows/R-CMD-check.yaml).

    Other continuous integration platforms will offer similar ways to
    make a key available as a secure environment variable.

### Using an encrypted secret in a request

To use an encrypted secret in a request, provide a zero-argument
function:

``` r

withr::local_envvar(YOURPACKAGE_KEY = "sOnbxxjnXosPZptx64_suQ")
api_key <- function() {
  secret_decrypt(
    "Kvff3Y3Qp9J00sO2O6hXxQ9WXW1Tr7sMuquERGdcXVvXtQ",
    "YOURPACKAGE_KEY"
  )
}

req <- request("https://example.com") |>
  req_headers(`X-API-Key` = api_key)

req |> req_dry_run()
#> GET / HTTP/1.1
#> accept: */*
#> accept-encoding: deflate, gzip, br, zstd
#> host: example.com
#> user-agent: httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0
#> x-api-key: <REDACTED>
req |> req_dry_run(secrets = "reveal")
#> GET / HTTP/1.1
#> accept: */*
#> accept-encoding: deflate, gzip, br, zstd
#> host: example.com
#> user-agent: httr2/1.3.0.9000 r-curl/8.2.0 libcurl/8.18.0
#> x-api-key: my-testing-api-key
```

### When secrets aren’t available

Your code won’t always have access to your secrets: your package key
will be missing on CRAN, on the personal machines of external
contributors, and in automated checks on their PRs. So your examples,
vignettes, and tests all need to work without error in these cases:

- In vignettes, use
  `knitr::opts_chunk(eval = httr2::secret_has_key("YOURPACKAGE_KEY"))`
  so that chunks are only evaluated if your key is available.
- In examples, surround code that requires your key with
  `if (httr2::secret_has_key("YOURPACKAGE_KEY")) {}`.
- In tests, you don’t need to do anything:
  [`secret_decrypt()`](https://httr2.r-lib.org/dev/reference/secrets.md)
  automatically `skip()`s the test if the key isn’t available.
