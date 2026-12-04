# secret_value() ------------------------------------------------------------

test_that("secret_value reveals in memory and redacts on display", {
  x <- secret_value("abc")
  expect_equal(secret_reveal(x), "abc")
  expect_snapshot({
    x
    str(x)
  })
})

test_that("secret_value checks its input", {
  expect_snapshot(error = TRUE, secret_value(1))
})

test_that("secret_value doesn't survive serialization", {
  x <- secret_value("super-secret")

  bytes <- serialize(x, NULL)
  expect_false(any(grepl("super-secret", bytes, fixed = TRUE)))

  x2 <- unserialize(bytes)
  expect_true(is_secret_dropped(x2))
  expect_snapshot(error = TRUE, secret_reveal(x2))
})

# secret_envvar() -----------------------------------------------------------

test_that("secret_envvar resolves at reveal time", {
  x <- secret_envvar("SECRET_ENVVAR_THAT_DOESNT_EXIST")
  withr::local_envvar(SECRET_ENVVAR_THAT_DOESNT_EXIST = "abc")
  expect_equal(secret_reveal(x), "abc")
})

test_that("secret_envvar errors if env var is missing", {
  local_mocked_bindings(is_testing = function() FALSE)
  expect_snapshot(error = TRUE, secret_reveal(secret_envvar("DOESNT_EXIST")))
})

test_that("secret_envvar shows the env var name on display", {
  expect_snapshot({
    x <- secret_envvar("NYTIMES_KEY")
    x
    str(x)
  })
})

test_that("secret_envvar checks its input", {
  expect_snapshot(error = TRUE, {
    secret_envvar(1)
    secret_envvar("")
  })
})

# function secrets ------------------------------------------------------------

test_that("function secrets are resolved on demand", {
  x <- secrets_resolve(\() "abc")
  expect_equal(x, "abc")
})

test_that("secrets must resolve to a single string", {
  expect_snapshot(error = TRUE, {
    secret_reveal(\() 1)
    secret_reveal(\() letters)
  })
})

test_that("function secrets redact on display", {
  expect_equal(secret_format(\() "x"), "<REDACTED (on-demand)>")
})
