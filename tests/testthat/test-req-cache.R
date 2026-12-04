test_that("nothing happens if cache not enabled", {
  req <- request("http://example.com")
  expect_equal(cache_pre_fetch(req), req)

  resp <- response()
  expect_equal(cache_post_fetch(req, resp), resp)
})

test_that("never retrieves POST request from cache", {
  req <- request("http://example.com") |>
    req_method("POST") |>
    req_cache(tempfile())

  # Fake an equivalent GET request in the cache
  resp <- response(
    200,
    headers = "Expires: Wed, 01 Jan 3000 00:00:00 GMT",
    body = charToRaw("abc")
  )
  cache_set(req, resp)

  expect_equal(cache_pre_fetch(req), req)
})

test_that("immutable objects retrieved directly from cache", {
  req <- request("http://example.com") |> req_cache(tempfile())
  resp <- response(
    200,
    headers = "Expires: Wed, 01 Jan 3000 00:00:00 GMT",
    body = charToRaw("abc")
  )
  cache_set(req, resp)

  expect_equal(cache_pre_fetch(req), resp)
})

test_that("cached cache header added to request", {
  req <- request("http://example.com") |> req_cache(tempfile())
  # If not cached, request returned as is
  req2 <- cache_pre_fetch(req)
  expect_equal(req2, req)

  resp <- response(
    200,
    headers = c('Etag: "abc"', "Last-Modified: Wed, 01 Jan 2020 00:00:00 GMT"),
    body = charToRaw("abc")
  )
  cache_set(req, resp)

  # After caching adds caching headers
  req3 <- cache_pre_fetch(req)
  expect_equal(
    req3$headers$`If-Modified-Since`,
    "Wed, 01 Jan 2020 00:00:00 GMT"
  )
  expect_equal(req3$headers$`If-None-Match`, '"abc"')
})

test_that("applies req_error() to responses from cache (#806)", {
  req <- request("http://example.com") |>
    req_cache(tempfile()) |>
    req_error(is_error = \(resp) TRUE)
  resp <- response(
    200,
    headers = "Expires: Wed, 01 Jan 3000 00:00:00 GMT",
    body = charToRaw("abc")
  )
  cache_set(req, resp)

  expect_error(req_perform(req), class = "httr2_http_200")
})

test_that("error can use cached value", {
  req <- request("http://example.com") |> req_cache(tempfile())
  resp <- response(200, body = charToRaw("OK"))
  cache_set(req, resp)

  expect_equal(cache_post_fetch(req, error_cnd()), error_cnd())

  req$policies$cache_use_on_error <- TRUE
  expect_equal(cache_post_fetch(req, error_cnd()), resp)
})

test_that("304 retains headers but gets cached body", {
  req <- request("http://example.com") |> req_cache(tempfile())
  resp <- response(200, headers = "X: 1", body = charToRaw("OK"))
  cache_set(req, resp)

  cached <- cache_post_fetch(req, response(304, headers = "X: 2"))
  expect_equal(resp_status(cached), 200)
  expect_equal(cached$headers$x, "2")
  expect_equal(cached$body, resp$body)

  cached <- cache_post_fetch(req, response(304, headers = "X: 3"))
  expect_equal(resp_status(cached), 200)
  expect_equal(cached$headers$x, "3")
  expect_equal(cached$body, resp$body)
})

test_that("304 doesn't override content-specific headers", {
  req <- request("http://example.com") |> req_cache(tempfile())
  headers <- c("Content-Length: 2", "Content-Type: text/plain")
  resp <- response(200, headers = headers, body = charToRaw("OK"))
  cache_set(req, resp)

  headers_304 <- c("Content-Length: 0", "Content-Type: text/html", "X: 1")
  cached <- cache_post_fetch(req, response(304, headers = headers_304))
  expect_equal(resp_header(cached, "content-length"), "2")
  expect_equal(resp_header(cached, "content-type"), "text/plain")
  expect_equal(resp_header(cached, "x"), "1")
})

test_that("can re-cache a disk body already in the cache (#840)", {
  req <- request("http://example.com") |> req_cache(tempfile())

  path <- local_write_lines("Hi there")
  resp <- response(200, headers = "Etag: ABC", body = new_path(path))
  cache_set(req, resp)

  # 304 reuses cached body (which lives in the cache), then re-caches it
  cached <- cache_post_fetch(req, response(304, headers = "X: 2"))
  body_path <- req_cache_path(req, ".body")
  expect_equal(cached$body, new_path(body_path))
  expect_equal(readLines(body_path), "Hi there")
})

test_that("automatically adds to cache", {
  req <- request("http://example.com") |> req_cache(tempfile())
  expect_true(is.null(cache_get(req)))

  resp <- response(200, headers = 'Etag: "abc"', body = charToRaw("OK"))
  cached <- cache_post_fetch(req, resp)
  expect_false(is.null(cache_get(req)))
  expect_equal(cache_get(req), resp)
})

test_that("cache emits useful debugging info", {
  req <- request("http://example.com") |> req_cache(tempfile(), debug = TRUE)
  resp <- response(
    200,
    headers = "Expires: Wed, 01 Jan 3000 00:00:00 GMT",
    body = charToRaw("abc")
  )

  expect_snapshot({
    "Immutable"
    invisible(cache_pre_fetch(req))
    invisible(cache_post_fetch(req, resp))
    invisible(cache_pre_fetch(req))
  })

  req <- request("http://example.com") |>
    req_cache(tempfile(), debug = TRUE, use_on_error = TRUE)
  resp <- response(200, headers = "X: 1", body = charToRaw("OK"))
  cache_set(req, resp)
  expect_snapshot({
    "freshness check"
    invisible(cache_pre_fetch(req))
    invisible(cache_post_fetch(req, response(304)))
    invisible(cache_post_fetch(req, error_cnd()))
  })
})

# cache -------------------------------------------------------------------

test_that("can get and set from cache", {
  req <- request("http://example.com") |> req_cache(tempfile())
  resp <- response(
    200,
    headers = list(
      Etag = "ABC",
      `content-type` = "application/json",
      other = "header"
    ),
    body = charToRaw(jsonlite::toJSON(list(a = jsonlite::unbox(1))))
  )

  cached_resp <- response(
    304,
    headers = list(
      Etag = "DEF",
      other = "new"
    )
  )

  expect_true(is.null(cache_get(req)))
  cache_set(req, resp)
  expect_false(is.null(cache_get(req)))

  resp_from_cache <- cache_get(req)
  expect_equal(resp_from_cache, resp)

  # Uses new headers if available, otherwise cached headers
  out_headers <- cache_headers(resp_from_cache, cached_resp)
  expect_equal(out_headers$`content-type`, "application/json")
  expect_equal(out_headers$Etag, "DEF")
  expect_equal(out_headers$other, "new")

  # If path is null can leave resp as is
  expect_equal(cache_body(resp_from_cache, NULL), resp$body)
  expect_equal(resp_body_json(resp_from_cache), list(a = 1L))
  # If path is set, need to save to path
  path <- tempfile()
  body <- cache_body(resp_from_cache, path)
  expect_equal(body, new_path(path))
  expect_equal(readLines(path, warn = FALSE), rawToChar(resp$body))
})

test_that("handles responses with files", {
  req <- request("http://example.com") |> req_cache(tempfile())

  path <- local_write_lines("Hi there")
  resp <- response(200, headers = "Etag: ABC", body = new_path(path))
  cache_set(req, resp)

  # File should be copied in cache directory, and response body updated
  body_path <- req_cache_path(req, ".body")
  expect_equal(readLines(body_path), "Hi there")

  resp_from_cache <- cache_get(req)
  expect_equal(resp_from_cache$body, new_path(body_path))

  # If path is null, just leave body as is, since req_body() already
  # papers over the differences
  expect_equal(cache_body(resp_from_cache, NULL), new_path(body_path))

  # If path is not null, copy to desired location, and update body
  path2 <- tempfile()
  body <- cache_body(resp_from_cache, path2)
  expect_equal(readLines(body), "Hi there")
  expect_equal(body, new_path(path2))
})

test_that("cache doesn't store the request", {
  req <- request("http://example.com") |>
    req_cache(tempfile()) |>
    req_options(userpwd = "user:SECRET")
  resp <- response(200, headers = "Etag: ABC", body = charToRaw("abc"))
  resp$request <- req
  cache_set(req, resp)

  expect_null(cache_get(req)$request)
})

test_that("cache files are only accessible to current user", {
  cache_dir <- file.path(withr::local_tempdir(), "cache")
  req <- request("http://example.com") |> req_cache(cache_dir)

  path <- local_write_lines("Hi there")
  resp <- response(200, headers = "Etag: ABC", body = new_path(path))
  cache_set(req, resp)

  # On Windows Sys.chmod() only affects the read-only attribute
  skip_on_os("windows")
  expect_equal(file.mode(cache_dir), as.octmode("700"))
  expect_equal(file.mode(req_cache_path(req, ".rds")), as.octmode("600"))
  expect_equal(file.mode(req_cache_path(req, ".body")), as.octmode("600"))
})

test_that("corrupt files are ignored", {
  cache_dir <- withr::local_tempdir()
  req <- request("http://example.com") |> req_cache(cache_dir)

  writeLines(letters, req_cache_path(req))
  expect_true(is.null(cache_get(req)))

  saveRDS(1:10, req_cache_path(req))
  expect_null(cache_get(req))
})

# vary --------------------------------------------------------------------

test_that("cached response only used if Vary headers match (#870)", {
  req <- request("http://example.com") |>
    req_cache(tempfile()) |>
    req_headers(Accept = "text/plain")
  resp <- response(200, headers = c("Etag: ABC", "Vary: Accept"))
  cache_set(req, resp)

  expect_equal(cache_get(req), resp)
  expect_null(cache_get(req_headers(req, Accept = "text/html")))
  expect_null(cache_get(req_headers(req, Accept = NULL)))
  # Other headers don't matter
  expect_equal(cache_get(req_headers(req, X = "1")), resp)
})

test_that("cache matches all Vary field lines", {
  req <- request("http://example.com") |>
    req_cache(withr::local_tempdir()) |>
    req_headers(Accept = "text/plain", `Accept-Language` = "en")
  resp <- response(
    200,
    headers = c("Etag: ABC", "Vary: Accept", "vary: Accept-Language")
  )
  cache_set(req, resp)

  expect_equal(cache_get(req), resp)
  expect_null(cache_get(req_headers(req, Accept = "text/html")))
  expect_null(cache_get(req_headers(req, `Accept-Language` = "fr")))
})

test_that("can vary by Authorization (#870)", {
  req <- request("http://example.com") |> req_cache(tempfile())
  req_a <- req_auth_bearer_token(req, "a")
  req_b <- req_auth_bearer_token(req, "b")

  resp <- response(200, headers = c("Etag: ABC", "Vary: Authorization"))
  cache_set(req_a, resp)
  expect_equal(cache_get(req_a), resp)
  expect_null(cache_get(req_b))
})

test_that("Vary considers headers added by auth signing (#870)", {
  req <- request("http://example.com") |> req_cache(tempfile())
  sign <- function(req, cache, token) req_auth_bearer_token(req, token)
  req_a <- req_auth_sign(req, sign, list(token = "a"), NULL)
  req_b <- req_auth_sign(req, sign, list(token = "b"), NULL)

  resp <- response(200, headers = c("Etag: ABC", "Vary: Authorization"))
  cache_set(req_a, resp)
  expect_equal(cache_get(req_a), resp)
  expect_null(cache_get(req_b))
  expect_null(cache_get(req))
})

test_that("cached value not used on error if Vary headers differ (#870)", {
  req <- request("http://example.com") |>
    req_cache(tempfile(), use_on_error = TRUE)
  resp <- response(200, headers = c("Etag: ABC", "Vary: Authorization"))
  cache_set(req_auth_bearer_token(req, "a"), resp)

  req_b <- req_auth_bearer_token(req, "b")
  expect_equal(cache_post_fetch(req_b, error_cnd()), error_cnd())
})

test_that("Vary headers aren't stored in plain text", {
  req <- request("http://example.com") |>
    req_cache(tempfile()) |>
    req_auth_bearer_token("SECRET")
  resp <- response(200, headers = c("Etag: ABC", "Vary: Authorization"))
  cache_set(req, resp)

  entry <- readRDS(req_cache_path(req))
  expect_no_match(unlist(entry$vary), "SECRET")
})

# pruning -----------------------------------------------------------------

test_that("pruning is throttled", {
  path <- withr::local_tempdir()
  req <- req_cache(request_test(), path = path)

  expect_true(cache_prune_if_needed(req))
  expect_false(cache_prune_if_needed(req))
  expect_true(cache_prune_if_needed(req, threshold = 0))

  the$cache_throttle[[path]] <- Sys.time() - 61
  expect_true(cache_prune_if_needed(req, threshold = 60))
})

test_that("can prune by number", {
  path <- withr::local_tempdir()
  file.create(file.path(path, c("a.rds", "b.rds", "c.rds")))
  Sys.sleep(0.1)
  file.create(file.path(path, c("d.rds")))

  cache_prune(path, list(n = 4, age = Inf, size = Inf), debug = TRUE)
  expect_equal(dir(path), c("a.rds", "b.rds", "c.rds", "d.rds"))

  expect_snapshot(
    cache_prune(path, list(n = 1, age = Inf, size = Inf), debug = TRUE)
  )
  expect_equal(dir(path), c("d.rds"))
})

test_that("can prune by age", {
  path <- withr::local_tempdir()
  file.create(file.path(path, c("a.rds", "b.rds")))
  Sys.setFileTime(file.path(path, "a.rds"), Sys.time() - 60)

  cache_prune(path, list(n = Inf, age = 120, size = Inf), debug = TRUE)
  expect_equal(dir(path), c("a.rds", "b.rds"))

  expect_snapshot({
    cache_prune(path, list(n = Inf, age = 30, size = Inf), debug = TRUE)
  })
  expect_equal(dir(path), "b.rds")
})

test_that("can prune by size", {
  path <- withr::local_tempdir()
  writeChar(paste0(letters, collapse = ""), file.path(path, "a.rds"))
  writeChar(paste0(letters, collapse = ""), file.path(path, "b.rds"))
  Sys.sleep(0.1)
  writeChar(paste0(letters, collapse = ""), file.path(path, "c.rds"))

  cache_prune(path, list(n = Inf, age = Inf, size = 200), debug = TRUE)
  expect_equal(dir(path), c("a.rds", "b.rds", "c.rds"))

  expect_snapshot({
    cache_prune(path, list(n = Inf, age = Inf, size = 50), debug = TRUE)
  })
  expect_equal(dir(path), "c.rds")
})

# headers -----------------------------------------------------------------

test_that("can parse Cache-Control header", {
  cache_control <- function(header) {
    resp_cache_control(response(headers = paste0("Cache-Control: ", header)))
  }

  expect_equal(
    cache_control("no-cache, no-store, max-age=0, must-revalidate"),
    list(
      flags = c("no-cache", "no-store", "must-revalidate"),
      `max-age` = "0"
    )
  )
  expect_equal(
    cache_control("max-age=3600"),
    list(flags = character(), `max-age` = "3600")
  )
  expect_null(resp_cache_control(response()))
})

test_that("correctly determines if response is cacheable", {
  is_cacheable <- function(...) {
    resp_is_cacheable(response(...))
  }

  expect_equal(is_cacheable(200, headers = "Expires: ABC"), TRUE)
  expect_equal(is_cacheable(200, headers = "Cache-Control: max-age=10"), TRUE)
  expect_equal(is_cacheable(200, headers = "Etag: ABC"), TRUE)
  expect_equal(
    is_cacheable(200, headers = c("Etag: ABC", "Cache-Control: no-store")),
    FALSE
  )
  expect_equal(
    is_cacheable(
      200,
      headers = c("Etag: ABC", "Cache-Control: private, no-store")
    ),
    FALSE
  )
  expect_equal(
    is_cacheable(200, headers = "Cache-Control: max-age=0, no-cache, no-store"),
    FALSE
  )
  expect_equal(is_cacheable(200, headers = c("Etag: ABC", "Vary: *")), FALSE)
  expect_equal(is_cacheable(200), FALSE)
  expect_equal(is_cacheable(404), FALSE)
  expect_equal(is_cacheable(method = "POST"), FALSE)
})

test_that("can extract cache info with correct types", {
  resp <- response(
    headers = c(
      "Expires: Wed, 01 Jan 2020 00:00:00 GMT",
      "Last-Modified: Wed, 01 Jan 2010 00:00:00 GMT",
      "Etag: \"abc\""
    )
  )
  info <- resp_cache_info(resp)

  expect_equal(info$expires, local_time("2020-01-01"))
  # passed as is back to server, so leave as string
  expect_equal(info$last_modified, "Wed, 01 Jan 2010 00:00:00 GMT")
  # quotes are part of the etag string
  expect_equal(info$etag, '"abc"')
})

test_that("can extract various expiry values", {
  # Prefer Date + max-age
  resp1 <- response(
    headers = c(
      "Date: Wed, 01 Jan 2020 00:00:00 GMT",
      "Cache-Control: max-age=3600",
      "Expiry: Wed, 01 Jan 2020 00:00:00 GMT"
    )
  )
  expect_equal(resp_cache_expires(resp1), local_time("2020-01-01 01:00"))

  # Fall back to Expires
  resp2 <- response(
    headers = c(
      "Expires: Wed, 01 Jan 2020 00:00:00 GMT"
    )
  )
  expect_equal(resp_cache_expires(resp2), local_time("2020-01-01 00:00"))

  # Returns NA if no expiry
  resp2 <- response()
  expect_equal(resp_cache_expires(resp2), NA)
})
