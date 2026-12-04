test_that("req_dry_run() returns useful data", {
  resp <- request("http://example.com") |>
    req_dry_run(quiet = TRUE, testing_headers = FALSE)
  expect_equal(resp$method, "GET")
  expect_equal(resp$path, "/")
  expect_match(resp$headers$`user-agent`, "libcurl")
})

test_that("body is shown", {
  req <- request("http://example.com")

  # can display UTF-8 characters
  req_utf8 <- req_body_raw(req, "Cenário", type = "text/plain")
  expect_snapshot(req_dry_run(req_utf8))

  # json is prettified by default
  req_json <- req_body_raw(req, '{"x":1,"y":true}', type = "application/json")
  expect_snapshot(req_dry_run(req_json))
  expect_snapshot(req_dry_run(req_json, pretty_json = FALSE))

  # doesn't show binary data
  req_binary <- req_body_raw(req, charToRaw("Cenário"))
  expect_snapshot(req_dry_run(req_binary))
})

test_that("authorization headers are redacted", {
  req <- request("http://example.com") |> req_auth_basic("user", "password")
  expect_snapshot(out <- req_dry_run(req))
  expect_equal(out$headers$authorization, redacted_sentinel())

  # unless specifically requested
  req <- request("http://example.com") |> req_auth_basic("user", "password")
  expect_snapshot(out <- req_dry_run(req, secrets = "reveal"))
  expect_equal(out$headers$authorization, "Basic dXNlcjpwYXNzd29yZA==")
})

test_that("req_dry_run(redact_headers =) is deprecated", {
  req <- request("http://example.com") |> req_auth_basic("user", "password")
  expect_snapshot(. <- req_dry_run(req, quiet = TRUE, redact_headers = FALSE))
})

test_that("body secrets are redacted", {
  req <- request("http://example.com") |>
    req_body_form(user = "hadley", password = secret_value("fake-password"))
  expect_snapshot(req_dry_run(req))

  req <- request("http://example.com") |>
    req_body_json(list(
      user = "hadley",
      password = secret_value("fake-password")
    ))
  expect_snapshot(req_dry_run(req))
})

test_that("body secrets can be revealed", {
  req <- request("http://example.com") |>
    req_body_form(user = "hadley", password = secret_value("fake-password"))
  expect_snapshot(req_dry_run(req, secrets = "reveal"))
})

test_that("headers added when signing are redacted", {
  req <- request("http://example.com") |>
    req_auth_aws_v4("id", "secret", aws_session_token = "token")
  out <- req_dry_run(req, quiet = TRUE)
  expect_equal(out$headers$authorization, redacted_sentinel())
  expect_equal(out$headers$`x-amz-security-token`, redacted_sentinel())
})

test_that("redacted dry run doesn't call credential providers", {
  boom <- function() cli::cli_abort("Provider called.")

  req <- request("http://example.com") |>
    req_headers(Token = boom) |>
    req_body_json(list(x = boom))
  expect_snapshot(req_dry_run(req))
})

test_that("doen't add space to urls (#567)", {
  req <- request("https://example.com/test:1:2")
  expect_output(req_dry_run(req), "test:1:2")
})

test_that("query strings are shown (#868)", {
  req <- request("http://example.com") |>
    req_url_path_append("example-path") |>
    req_url_query(a = "1", b = "2", c = "3")
  expect_snapshot(out <- req_dry_run(req))
  expect_equal(out$path, "/example-path")
  expect_equal(out$query, "?a=1&b=2&c=3")

  out <- req_dry_run(request("http://example.com"), quiet = TRUE)
  expect_equal(out$query, "")
})
