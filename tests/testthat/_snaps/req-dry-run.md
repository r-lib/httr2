# body is shown

    Code
      req_dry_run(req_utf8)
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: text/plain
      
      Cenário

---

    Code
      req_dry_run(req_json)
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: application/json
      
      {
        "x": 1,
        "y": true
      }

---

    Code
      req_dry_run(req_json, pretty_json = FALSE)
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: application/json
      
      {"x":1,"y":true}

---

    Code
      req_dry_run(req_binary)
    Output
      POST / HTTP/1.1
      accept: */*
      
      <8 bytes>

# authorization headers are redacted

    Code
      out <- req_dry_run(req)
    Output
      GET / HTTP/1.1
      accept: */*
      authorization: <REDACTED>
      

---

    Code
      out <- req_dry_run(req, secrets = "reveal")
    Output
      GET / HTTP/1.1
      accept: */*
      authorization: Basic dXNlcjpwYXNzd29yZA==
      

# req_dry_run(redact_headers =) is deprecated

    Code
      . <- req_dry_run(req, quiet = TRUE, redact_headers = FALSE)
    Condition
      Warning:
      The `redact_headers` argument of `req_dry_run()` is deprecated as of httr2 1.4.0.
      i Please use the `secrets` argument instead.

# body secrets are redacted

    Code
      req_dry_run(req)
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: application/x-www-form-urlencoded
      
      user=hadley&password=%3CREDACTED%3E

---

    Code
      req_dry_run(req)
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: application/json
      
      {
        "user": "hadley",
        "password": "<REDACTED>"
      }

# body secrets can be revealed

    Code
      req_dry_run(req, secrets = "reveal")
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: application/x-www-form-urlencoded
      
      user=hadley&password=fake-password

# redacted dry run doesn't call credential providers

    Code
      req_dry_run(req)
    Output
      POST / HTTP/1.1
      accept: */*
      content-type: application/json
      token: <REDACTED>
      
      {
        "x": "<REDACTED (on-demand)>"
      }

# query strings are shown (#868)

    Code
      out <- req_dry_run(req)
    Output
      GET /example-path?a=1&b=2&c=3 HTTP/1.1
      accept: */*
      

