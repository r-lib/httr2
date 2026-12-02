test_that("secret_map passes plain values through", {
  expect_equal(secret_map("x", toupper), "X")
})

test_that("secret_map wraps secrets, preserving redaction", {
  withr::local_envvar(SECRET_ENVVAR_TEST = "abc")

  x <- secret_map(secret_envvar("SECRET_ENVVAR_TEST"), toupper)
  expect_true(is_secret_mapped(x))
  expect_equal(secret_reveal(x), "ABC")
  expect_equal(secret_format(x), "<REDACTED (env: SECRET_ENVVAR_TEST)>")

  x <- secret_map(secret_value("abc"), toupper)
  expect_equal(secret_reveal(x), "ABC")
  expect_equal(secret_format(x), "<REDACTED>")

  x <- secret_map(obfuscated("JKWA-5KOJpjZcuwVYjILoayq4A"), toupper)
  expect_equal(secret_reveal(x), "ABC")
  expect_equal(secret_format(x), "<REDACTED (obfuscated)>")

  x <- secret_map(\() "abc", toupper)
  expect_equal(secret_reveal(x), "ABC")
  expect_equal(secret_format(x), "<REDACTED (on-demand)>")
})

test_that("mapped function must resolve to a string", {
  x <- secret_map(\() "abc", \(x) 1)
  expect_snapshot(error = TRUE, secret_reveal(x))
})

test_that("secret_map maps compose in order", {
  x <- secret_map(\() "a", \(x) paste0(x, "b"))
  x <- secret_map(x, toupper)
  expect_equal(secret_reveal(x), "AB")
})

test_that("mapped secret_envvar survives serialization", {
  path <- withr::local_tempfile()
  x <- secret_map(secret_envvar("SECRET_ENVVAR_TEST"), toupper)
  saveRDS(x, path)

  withr::local_envvar(SECRET_ENVVAR_TEST = "abc")
  expect_equal(secret_reveal(readRDS(path)), "ABC")
})
