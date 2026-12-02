test_that("secrets_resolve operates recursively", {
  expect_equal(secrets_resolve(NULL), NULL)
  expect_equal(secrets_resolve("x"), "x")
  expect_equal(
    secrets_resolve(list(list(obfuscated("qw6Ua_n2LR_xzuk2uqp2dhb5OaE")))),
    list(list("test"))
  )
})

test_that("secrets_resolve can control behaviour", {
  x <- list(obfuscated("JKWA-5KOJpjZcuwVYjILoayq4A"))
  expect_equal(secrets_resolve(x, "reveal"), list("abc"))
  expect_equal(secrets_resolve(x, "redact"), list("<REDACTED (obfuscated)>"))
  expect_equal(secrets_resolve(x, "remove"), list(NULL))
})

test_that("secrets_resolve applies handle at every level of nesting", {
  x <- list(
    a = list(b = list(obfuscated("JKWA-5KOJpjZcuwVYjILoayq4A"), "plain"))
  )
  expect_equal(
    secrets_resolve(x, "reveal"),
    list(a = list(b = list("abc", "plain")))
  )
  expect_equal(
    secrets_resolve(x, "redact"),
    list(a = list(b = list("<REDACTED (obfuscated)>", "plain")))
  )
  expect_equal(
    secrets_resolve(x, "remove"),
    list(a = list(b = list(NULL, "plain")))
  )
})

test_that("secret_freeze freezes dynamic secrets", {
  frozen <- secret_freeze(\() "abc")
  expect_true(is_secret_value(frozen))
  expect_equal(secret_reveal(frozen), "abc")
})

test_that("secret_freeze passes through other values", {
  x <- secret_value("abc")
  expect_identical(secret_freeze(x), x)
  expect_identical(secret_freeze("abc"), "abc")
})
