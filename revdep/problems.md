# apifetch (0.2.0)

* GitHub: <https://github.com/StrategicProjects/apifetch>
* Email: <mailto:leite@castlab.org>
* GitHub mirror: <https://github.com/cran/apifetch>

Run `revdepcheck::cloud_details(, "apifetch")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       > library(apifetch)
       > 
       > test_check("apifetch")
       Saving _problems/test-api-43.R
       Saving _problems/test-api-44.R
       [ FAIL 2 | WARN 0 | SKIP 0 | PASS 57 ]
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test-api.R:43:3'): pagination strategies attach params correctly ──
       Expected `hdr$headers$limit` to equal 10L.
       Differences:
       `actual` is a character vector ('10')
       `expected` is an integer vector (10)
       
       ── Failure ('test-api.R:44:3'): pagination strategies attach params correctly ──
       Expected `hdr$headers$offset` to equal 5L.
       Differences:
       `actual` is a character vector ('5')
       `expected` is an integer vector (5)
       
       
       [ FAIL 2 | WARN 0 | SKIP 0 | PASS 57 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# BigDataPE (0.3.0)

* GitHub: <https://github.com/StrategicProjects/BigDataPE>
* Email: <mailto:leite@castlab.org>
* GitHub mirror: <https://github.com/cran/BigDataPE>

Run `revdepcheck::cloud_details(, "BigDataPE")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       `expected` is an integer vector (2)
       
       ── Failure ('test-bigdatape.R:61:3'): bdpe_fetch_data() sends the raw token and paging headers ──
       Expected `req$headers$offset` to equal 3L.
       Differences:
       `actual` is a character vector ('3')
       `expected` is an integer vector (3)
       
       ── Failure ('test-bigdatape.R:70:3'): bdpe_fetch_chunks() requests 50000 records per chunk by default ──
       Expected `env$requests[[1]]$headers$limit` to equal 50000L.
       Differences:
       `actual` is a character vector ('50000')
       `expected` is an integer vector (50000)
       
       ── Error ('test-bigdatape.R:82:3'): bdpe_fetch_chunks() pages through the data and drops Mensagem ──
       Error in `vapply(env$requests, function(r) r$headers$offset %||% 0L, integer(1))`: values must be type 'integer',
        but FUN(X[[2]]) result is type 'character'
       Backtrace:
           ▆
        1. └─base::vapply(...) at test-bigdatape.R:82:3
       
       [ FAIL 4 | WARN 0 | SKIP 0 | PASS 15 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# brickster (0.2.16)

* GitHub: <https://github.com/databrickslabs/brickster>
* Email: <mailto:zac@databricks.com>
* GitHub mirror: <https://github.com/cran/brickster>

Run `revdepcheck::cloud_details(, "brickster")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
         9. │             │ └─testthat::quasi_label(enquo(object), label)
        10. │             │   └─rlang::eval_bare(expr, quo_get_env(quo))
        11. │             └─rlang::wref_value(req$headers$Authorization)
        12. └─rlang::abort(message = message)
       ── Error ('test-sql-execution-helpers-offline.R:129:11'): INLINE query fetches ordered chunks for limit 8 ──
       Error in `rlang::wref_value(req$headers$Authorization)`: `x` must be a weak reference object
       Backtrace:
            ▆
         1. ├─brickster::db_sql_query(...) at test-sql-execution-helpers-offline.R:136:7
         2. │ └─brickster:::db_sql_fetch_results(...)
         3. │   └─brickster:::db_sql_fetch_inline(...)
         4. │     └─purrr::reduce(...)
         5. │       └─purrr:::reduce_impl(.x, .f, ..., .init = .init, .dir = .dir)
         6. │         └─brickster (local) fn(out, elt, ...)
         7. │           └─brickster:::db_perform_request(req)
         8. │             ├─testthat::expect_identical(...) at test-sql-execution-helpers-offline.R:129:11
         9. │             │ └─testthat::quasi_label(enquo(object), label)
        10. │             │   └─rlang::eval_bare(expr, quo_get_env(quo))
        11. │             └─rlang::wref_value(req$headers$Authorization)
        12. └─rlang::abort(message = message)
       
       [ FAIL 8 | WARN 0 | SKIP 23 | PASS 1655 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# ctoclient (0.2.3)

* GitHub: <https://github.com/guturago/ctoclient>
* Email: <mailto:girjagutama@gmail.com>
* GitHub mirror: <https://github.com/cran/ctoclient>

Run `revdepcheck::cloud_details(, "ctoclient")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       x Reading locating_households form metadata [18ms]
       
       [ FAIL 2 | WARN 2 | SKIP 1 | PASS 358 ]
       
       ══ Skipped tests (1) ═══════════════════════════════════════════════════════════
       • CTO_SERVER is not set (1): 'test-ctoclient.R:140:7'
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test-ctoclient.R:64:9'): Form endpoints work ──────────────────────
       Expected `cto_form_attachment("household_listing", dir = tempdir(), overwrite = TRUE)` not to throw any errors.
       Actually got a <httptest2_request> with message:
         An unexpected request was made:
         GET https://sctopackagetest.surveycto.com/forms/household_listing/files?t=1796417002680.69
         Expected mock file: /household_listing/files.69.*
       ── Failure ('test-ctoclient.R:124:9'): Form files endpoints work ───────────────
       Expected `cto_form_languages(form_id)` not to throw any errors.
       Actually got a <httptest2_request> with message:
         An unexpected request was made:
         GET https://sctopackagetest.surveycto.com/forms/locating_households/languages?t=1796417003409.04
         Expected mock file: /locating_households/languages.04.*
       
       [ FAIL 2 | WARN 2 | SKIP 1 | PASS 358 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# GitStats (2.5.2)

* GitHub: <https://github.com/r-world-devs/GitStats>
* Email: <mailto:banasmaciek@gmail.com>
* GitHub mirror: <https://github.com/cran/GitStats>

Run `revdepcheck::cloud_details(, "GitStats")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       Expected `gl_repos_urls_with_code_in_files` to have type "character".
       Actual type: "NULL"
       ── Failure ('test-get_urls_repos-GitLab.R:190:3'): get_repos_urls_with_code_from_repos returns repositories URLS ──
       Expected `length(gl_repos_urls_with_code_in_files)` > 0.
       Actual comparison: 0.0 <= 0.0
       Difference: 0.0 <= 0
       ── Failure ('test-get_urls_repos-GitStats.R:36:3'): get_repos_urls_from_hosts gets data with_code in_files from the hosts ──
       Expected `any(grepl("gitlab.com", repos_urls_from_hosts_with_code_in_files))` to be TRUE.
       Differences:
       `actual`:   FALSE
       `expected`: TRUE 
       
       ── Failure ('test-get_urls_repos-GitStats.R:108:3'): get_repos_urls gets vector of repository URLS ──
       Expected `length(repos_urls)` > 1.
       Actual comparison: 1.0 <= 1.0
       Difference: 0.0 <= 0
       ── Failure ('test-get_urls_repos-GitStats.R:132:3'): get_repos_urls gets vector of repository URLS ──
       Expected `length(repos_urls)` > 1.
       Actual comparison: 1.0 <= 1.0
       Difference: 0.0 <= 0
       
       [ FAIL 10 | WARN 0 | SKIP 160 | PASS 1383 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# meetupr (0.3.1)

* GitHub: <https://github.com/rladies/meetupr>
* Email: <mailto:a.m.mowinckel@psykologi.uio.no>
* GitHub mirror: <https://github.com/cran/meetupr>

Run `revdepcheck::cloud_details(, "meetupr")` for more info

## Newly broken

*   checking examples ... ERROR
     ```
     ...
     > meetupr:::mock_if_no_auth()
     > ## End(Don't show)
     > get_group_events("rladies-lagos", "past")
     Error:
     ! Failed to find matching request in active cassette,
       "get_group_events".
     ℹ Use `local_vcr_configure_log()` to get more details.
     ℹ Learn more in `vignette(vcr::debugging)`.
     Backtrace:
          ▆
       1. └─meetupr::get_group_events("rladies-lagos", "past")
       2.   └─meetupr:::execute(...)
       3.     ├─S7::S7_dispatch()
       4.     └─meetupr (local) `method(execute, meetupr::meetupr_template)`(...)
       5.       └─meetupr:::execute_from_template(...)
       6.         └─meetupr::meetupr_query(graphql = template, ..., .envir = .envir)
       7.           ├─httr2::resp_body_json(...)
       8.           │ └─httr2:::check_response(resp)
       9.           │   └─httr2:::is_response(resp)
      10.           └─httr2::req_perform(httr2::req_error(req, body = handle_api_error))
      11.             └─vcr (local) mock(req)
      12.               └─RequestHandlerHttr2$new(req)$handle()
      13.                 └─cli::cli_abort(...)
      14.                   └─rlang::abort(...)
     Execution halted
     ```

*   checking re-building of vignette outputs ... ERROR
     ```
     ...
       2.   └─meetupr:::execute(...)
       3.     ├─S7::S7_dispatch()
       4.     └─meetupr (local) `method(execute, meetupr::meetupr_template)`(...)
       5.       └─meetupr:::execute_from_template(...)
       6.         └─meetupr::meetupr_query(graphql = template, ..., .envir = .envir)
       7.           ├─httr2::resp_body_json(...)
       8.           │ └─httr2:::check_response(resp)
       9.           │   └─httr2:::is_response(resp)
      10.           └─httr2::req_perform(httr2::req_error(req, body = handle_api_error))
      11.             └─vcr (local) mock(req)
      12.               └─RequestHandlerHttr2$new(req)$handle()
     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     
     Error: processing vignette 'meetupr.Rmd' failed with diagnostics:
     Failed to find matching request in active cassette,
     "meetupr-upcoming-events".
     ℹ Use `local_vcr_configure_log()` to get more details.
     ℹ Learn more in `vignette(vcr::debugging)`.
     --- failed re-building ‘meetupr.Rmd’
     
     SUMMARY: processing the following files failed:
       ‘graphql.Rmd’ ‘meetupr.Rmd’
     
     Error: Vignette re-building failed.
     Execution halted
     ```

# nadaverse (0.2.0)

* GitHub: <https://github.com/guturago/nadaverse>
* Email: <mailto:girjagutama@gmail.com>
* GitHub mirror: <https://github.com/cran/nadaverse>

Run `revdepcheck::cloud_details(, "nadaverse")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       * unhcr: United Nations High Commissioner for Refugees
       (<https://microdata.unhcr.org>)
       * wb: The World Bank (<https://microdata.worldbank.org>)
       * who: World Health Organization Health Information Systems
       (<https://apps.who.int/healthinfo/systems/surveydata/index.php/catalog>)
       * zambia: Zambia Statistics Agency (<https://nada.zamstats.gov.zm>)
       Saving _problems/test-nadaverse-225.R
       [ FAIL 1 | WARN 0 | SKIP 4 | PASS 205 ]
       
       ══ Skipped tests (4) ═══════════════════════════════════════════════════════════
       • On CRAN (4): 'test-nadaverse.R:15:1', 'test-nadaverse.R:32:1',
         'test-nadaverse.R:41:1', 'test-nadaverse.R:112:5'
       
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Failure ('test-nadaverse.R:202:9'): Test search parameters ──────────────────
       Expected `{ ... }` not to throw any errors.
       Actually got a <httptest2_request> with message:
         An unexpected request was made:
         GET https://microdata.worldbank.org/index.php/api/catalog/search?from=2015&to=2025&country=ETH|UGA&inc_iso=TRUE&collection=LSMS&created=2015%2F04%2F01-2025%2F04%2F20&dtype=open,direct&sort_by=year&sort_order=asc&ps=15&page=1&format=json
         Expected mock file: microdata.worldbank.org/search-bb219e.*
       
       [ FAIL 1 | WARN 0 | SKIP 4 | PASS 205 ]
       Error:
       ! Test failures.
       Execution halted
     ```

*   checking re-building of vignette outputs ... ERROR
     ```
     ...
     Expected mock file: microdata.worldbank.org/search-9dd4e4.*
     ---
     Backtrace:
         ▆
      1. └─nadaverse::search_catalog("wb", country = c("ETH", "UGA"), ps = 5)
      2.   └─nadaverse:::nada_perform(req)
      3.     └─httr2::req_perform(req)
      4.       └─httptest2 (local) mock(req)
      5.         └─httptest2:::stop_request(req)
     ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
     
     Error: processing vignette 'searching.Rmd' failed with diagnostics:
     An unexpected request was made:
     GET https://microdata.worldbank.org/index.php/api/catalog/search?country=ETH|UGA&ps=5&format=json
     Expected mock file: microdata.worldbank.org/search-9dd4e4.*
     --- failed re-building ‘searching.Rmd’
     
     --- re-building ‘studies.Rmd’ using rmarkdown
     --- finished re-building ‘studies.Rmd’
     
     SUMMARY: processing the following file failed:
       ‘searching.Rmd’
     
     Error: Vignette re-building failed.
     Execution halted
     ```

# orderly (2.0.3)

* GitHub: <https://github.com/mrc-ide/orderly>
* Email: <mailto:rich.fitzjohn@gmail.com>
* GitHub mirror: <https://github.com/cran/orderly>

Run `revdepcheck::cloud_details(, "orderly")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       ══ Failed tests ════════════════════════════════════════════════════════════════
       ── Error ('test-outpack-http-client.R:31:3'): client can add headers ───────────
       Error in `rlang::wref_value(headers$Authorization)`: `x` must be a weak reference object
       Backtrace:
           ▆
        1. ├─testthat::expect_equal(...) at test-outpack-http-client.R:31:3
        2. │ └─testthat::quasi_label(enquo(object), label)
        3. │   └─rlang::eval_bare(expr, quo_get_env(quo))
        4. ├─rlang::wref_value(headers$Authorization)
        5. └─rlang::abort(message = message)
       ── Error ('test-outpack-http-client.R:155:3'): can add customization to the client ──
       Error in `rlang::wref_value(headers$Authorization)`: `x` must be a weak reference object
       Backtrace:
           ▆
        1. ├─testthat::expect_equal(...) at test-outpack-http-client.R:155:3
        2. │ └─testthat::quasi_label(enquo(object), label)
        3. │   └─rlang::eval_bare(expr, quo_get_env(quo))
        4. ├─rlang::wref_value(headers$Authorization)
        5. └─rlang::abort(message = message)
       
       [ FAIL 2 | WARN 0 | SKIP 17 | PASS 2202 ]
       Error:
       ! Test failures.
       Execution halted
       Ran 16/16 deferred expressions
     ```

# rlmstudio (0.4.1)

* GitHub: <https://github.com/jmgirard/rlmstudio>
* Email: <mailto:me@jmgirard.com>
* GitHub mirror: <https://github.com/cran/rlmstudio>

Run `revdepcheck::cloud_details(, "rlmstudio")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
         6. │     └─rlang::eval_bare(quo_get_expr(.quo), quo_get_env(.quo))
         7. └─rlmstudio::lms_unload("a-model", k = httr2::obfuscated("ZlWnhbI6ADhSZmQTw4PEnw"))
         8.   ├─httr2::req_error(...)
         9.   │ └─httr2:::check_request(req)
        10.   │   └─httr2:::is_request(req)
        11.   └─rlmstudio:::rlm_req_body(...)
        12.     ├─httr2::req_body_raw(req, rlm_json_text(body), type = "application/json")
        13.     └─rlmstudio:::rlm_json_text(body)
        14.       └─jsonlite::toJSON(x, auto_unbox = TRUE, digits = 22, null = "null")
        15.         ├─jsonlite:::asJSON(...)
        16.         └─jsonlite:::asJSON(...)
        17.           └─jsonlite (local) .local(x, ...)
        18.             └─base::vapply(...)
        19.               ├─jsonlite (local) FUN(X[[i]], ...)
        20.               └─jsonlite (local) FUN(X[[i]], ...)
        21.                 └─jsonlite (local) .local(x, ...)
        22.                   ├─jsonlite:::asJSON(...)
        23.                   └─jsonlite:::asJSON(...)
        24.                     └─jsonlite (local) .local(x, ...)
        25.                       └─jsonlite:::stop("No method asJSON S3 class: ", class(x))
       
       [ FAIL 1 | WARN 498 | SKIP 19 | PASS 10361 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# shinyOAuth (0.9.0)

* GitHub: <https://github.com/lukakoning/shinyOAuth>
* Email: <mailto:koningluka@gmail.com>
* GitHub mirror: <https://github.com/cran/shinyOAuth>

Run `revdepcheck::cloud_details(, "shinyOAuth")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
        23.           ├─shinyOAuth:::with_trace_id(...)
        24.           │ └─base::force(code)
        25.           ├─shinyOAuth:::with_otel_span(...)
        26.           │ └─base::eval(code, envir = parent.frame())
        27.           │   └─base::eval(code, envir = parent.frame())
        28.           ├─shinyOAuth:::with_otel_span(...)
        29.           │ └─base::eval(code, envir = parent.frame())
        30.           │   └─base::eval(code, envir = parent.frame())
        31.           └─shinyOAuth:::req_with_retry(req, idempotent = TRUE)
        32.             └─shinyOAuth:::validate_http_request_headers(req)
        33.               └─shinyOAuth:::validate_http_headers(req[["headers"]], allow_removal = TRUE)
        34.                 └─shinyOAuth:::err_input(problem)
        35.                   └─shinyOAuth:::err_abort(msg, class = "shinyOAuth_input_error", context = context)
        36.                     └─rlang::abort(...)
       ── Failure ('test-smart-exact-members.R:92:3'): SMART extension URLs never become credential destinations ──
       Expected `authorization` to be identical to `paste0("Basic ", openssl::base64_encode(charToRaw("example:example-client-secret")))`.
       Differences:
       `actual` is an S3 object of class <httr2_secret_value/httr2_secret>, an environment
       `expected` is a character vector ('Basic ZXhhbXBsZTpleGFtcGxlLWNsaWVudC1zZWNyZXQ=')
       
       
       [ FAIL 2 | WARN 4 | SKIP 9 | PASS 3046 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# socratadata (0.1.1)

* GitHub: <https://github.com/ryanzomorrodi/socratadata>
* Email: <mailto:rzomor2@uic.edu>
* GitHub mirror: <https://github.com/cran/socratadata>

Run `revdepcheck::cloud_details(, "socratadata")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       Expected mock file: api.us.socrata.com/api/catalog/v1-2242b3.*
       Backtrace:
           ▆
        1. └─socratadata::soc_discover(ids = c("zidz-sdfj", "xzkq-xp2w")) at test-soc_discovery.R:41:7
        2.   └─httr2::req_perform(req)
        3.     └─httptest2 (local) mock(req)
        4.       └─httptest2:::stop_request(req)
        5.         └─rlang::abort(out, mockfile = req$mockfile, class = "httptest2_request")
       ── Error ('test-soc_discovery.R:59:7'): only ───────────────────────────────────
       <httptest2_request/rlang_error/error/condition>
       Error in `stop_request(req)`: An unexpected request was made:
       GET https://api.us.socrata.com/api/catalog/v1?limit=10&only=dataset,story
       Expected mock file: api.us.socrata.com/api/catalog/v1-d0984b.*
       Backtrace:
           ▆
        1. └─socratadata::soc_discover(only = c("dataset", "story"), limit = 10) at test-soc_discovery.R:59:7
        2.   └─httr2::req_perform(req)
        3.     └─httptest2 (local) mock(req)
        4.       └─httptest2:::stop_request(req)
        5.         └─rlang::abort(out, mockfile = req$mockfile, class = "httptest2_request")
       
       [ FAIL 3 | WARN 0 | SKIP 17 | PASS 47 ]
       Error:
       ! Test failures.
       Execution halted
     ```

# webmockr (2.2.0)

* GitHub: <https://github.com/ropensci/webmockr>
* Email: <mailto:myrmecocystus+r@gmail.com>
* GitHub mirror: <https://github.com/cran/webmockr>

Run `revdepcheck::cloud_details(, "webmockr")` for more info

## Newly broken

*   checking tests ... ERROR
     ```
     ...
       Backtrace:
            ▆
         1. ├─testthat::expect_s3_class(req_perform(req), "httr2_response") at test-wi_th.R:287:3
         2. │ └─testthat::quasi_label(enquo(object))
         3. │   └─rlang::eval_bare(expr, quo_get_env(quo))
         4. └─httr2::req_perform(req)
         5.   └─webmockr (local) mock(req)
         6.     └─Httr2Adapter$new()$handle_request(req)
         7.       └─webmockr:::request_is_in_cache(request_signature)
         8.         └─webmockr_stub_registry$is_registered(request_signature)
         9.           └─self$request_stub_for(x, count = FALSE)
        10.             └─base::vapply(...)
        11.               └─webmockr (local) FUN(X[[i]], ...)
        12.                 └─tmp$matches(request_signature)
        13.                   └─self$headers_pattern$matches(request_signature$headers)
        14.                     └─webmockr:::headers_flatten(headers)
        15.                       └─base::lapply(x[!is_redacted], paste, collapse = ",")
        16.                         └─base (local) FUN(X[[i]], ...)
        17.                           ├─base::as.character(`<S3: httr2_secret_value>`)
        18.                           └─base::as.character.default(`<S3: httr2_secret_value>`)
       
       [ FAIL 1 | WARN 0 | SKIP 53 | PASS 779 ]
       Error:
       ! Test failures.
       Execution halted
     ```

