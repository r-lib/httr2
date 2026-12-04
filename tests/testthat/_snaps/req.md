# req has basic print method

    Code
      req <- request("https://example.com")
      req
    Output
      <httr2_request>
      GET https://example.com
      Body: empty
    Code
      req_body_raw(req, "Test")
    Output
      <httr2_request>
      POST https://example.com
      Body: a string
    Code
      req_body_multipart(req, Test = 1)
    Output
      <httr2_request>
      POST https://example.com
      Body: multipart data

# printing headers works with {}

    Code
      req_headers(request("http://test"), x = "{z}", `{z}` = "x")
    Output
      <httr2_request>
      GET http://test
      Headers:
      * x  : "{z}"
      * {z}: "x"
      Body: empty

# individually prints repeated headers

    Code
      req_headers(request("https://example.com"), A = 1:3)
    Output
      <httr2_request>
      GET https://example.com
      Headers:
      * A: "1,2,3"
      Body: empty

# print(redact_headers =) is deprecated

    Code
      . <- capture.output(print(req, redact_headers = FALSE))
    Condition
      Warning:
      The `redact_headers` argument of `print.httr2_request()` is deprecated as of httr2 1.4.0.
      i Please use the `secrets` argument instead.

# check_request() gives useful error

    Code
      check_request(1)
    Condition
      Error:
      ! `1` must be an HTTP request object, not the number 1.

