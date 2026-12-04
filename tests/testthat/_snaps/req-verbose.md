# can request verbose record of request

    Code
      . <- req_perform(verbose_resp)
    Output
      <- HTTP/1.1 200 OK
      <- Connection: close
      <- Content-Type: application/json
      <- 
      << {
      <<   "x": 1
      << }

---

    Code
      . <- req_perform(verbose_req)
    Output
      -> POST /test HTTP/1.1
      -> Host: http://example.com
      -> Content-Type: text/plain
      -> Content-Length: 17
      -> 
      >> This is some text

# redacts headers as needed

    Code
      . <- req_perform(req)
    Output
      -> GET / HTTP/1.1
      -> Host: http://example.com
      -> Authorization: <REDACTED>
      -> 

# can display compressed bodies

    Code
      . <- req_perform(req)
    Output
      <- HTTP/1.1 200 OK
      <- Content-Type: application/json
      <- Content-Encoding: gzip
      <- 
      << {
      <<   "args": {
      << 
      <<   },
      <<   "data": {
      << 
      <<   },
      <<   "files": {
      << 
      <<   },
      <<   "form": {
      << 
      <<   },
      <<   "headers": {
      <<     "Host": "http://example.com"
      <<   },
      <<   "json": {
      << 
      <<   },
      <<   "method": "get",
      <<   "path": "/gzip",
      <<   "origin": "127.0.0.1",
      <<   "url": "<webfakes>/gzip",
      <<   "gzipped": true
      << }

# response json is automatically prettified

    Code
      . <- req_perform(req)
    Output
      << {
      <<   "foo": "bar",
      <<   "baz": [
      <<     1,
      <<     2,
      <<     3
      <<   ]
      << }

---

    Code
      . <- req_perform(req)
    Output
      << {"foo":"bar","baz":[1,2,3]}

# request body secrets are redacted by default

    Code
      . <- req_perform(req)
    Output
      >> {
      >>   "user": "hadley",
      >>   "password": "<REDACTED>"
      >> }

# form body secrets are redacted by default

    Code
      . <- req_perform(req)
    Output
      >> user=hadley&password=<REDACTED>

# multipart bodies with secrets are redacted

    Code
      . <- req_perform(req)
    Output
      >> --------------------------<boundary>
      >> Content-Disposition: form-data; name="user"
      >> 
      >> hadley
      >> --------------------------<boundary>
      >> Content-Disposition: form-data; name="password"
      >> 
      >> <REDACTED>
      >> --------------------------<boundary>--
      >> 

# request body secrets can be revealed with explicit opt-in

    Code
      . <- req_perform(req)
    Output
      >> {
      >>   "user": "hadley",
      >>   "password": "s3cret"
      >> }

# redact_headers is deprecated

    Code
      . <- req_verbose(req, redact_headers = TRUE)
    Condition
      Warning:
      The `redact_headers` argument of `req_verbose()` is deprecated as of httr2 1.4.0.
      i Please use the `secrets` argument instead.

# request json is automatically prettified

    Code
      . <- req_perform(req)
    Output
      >> {
      >>   "foo": "bar",
      >>   "baz": [
      >>     1,
      >>     2,
      >>     3
      >>   ]
      >> }

---

    Code
      . <- req_perform(req)
    Output
      >> {"foo":"bar","baz":[1,2,3]}

