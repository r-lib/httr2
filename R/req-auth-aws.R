#' Sign a request with the AWS SigV4 signing protocol
#'
#' This is a custom auth protocol implemented by AWS.
#'
#' @inheritParams req_perform
#' @param aws_access_key_id,aws_secret_access_key AWS key and secret. Each can
#'   be a string or a secret (see [secret_value()]).
#' @param aws_session_token AWS session token, if required. Can be a string or
#'   a secret (see [secret_value()]).
#' @param aws_service,aws_region The AWS service and region to use for the
#'   request. If not supplied, will be automatically parsed from the URL
#'   hostname.
#' @export
#' @examplesIf httr2:::has_paws_credentials()
#' creds <- paws.common::locate_credentials()
#' model_id <- "anthropic.claude-3-5-sonnet-20240620-v1:0"
#' req <- request("https://bedrock-runtime.us-east-1.amazonaws.com")
#' # https://docs.aws.amazon.com/bedrock/latest/APIReference/API_runtime_Converse.html
#' req <- req_url_path_append(req, "model", model_id, "converse")
#' req <- req_body_json(req, list(
#'   messages = list(list(
#'     role = "user",
#'     content = list(list(text = "What's your name?"))
#'   ))
#' ))
#' req <- req_auth_aws_v4(
#'   req,
#'   aws_access_key_id = creds$access_key_id,
#'   aws_secret_access_key = creds$secret_access_key,
#'   aws_session_token = creds$session_token
#' )
#' resp <- req_perform_connection(req)
#' str(resp_body_json(resp))
req_auth_aws_v4 <- function(
  req,
  aws_access_key_id,
  aws_secret_access_key,
  aws_session_token = NULL,
  aws_service = NULL,
  aws_region = NULL
) {
  check_request(req)
  check_string_or_secret(aws_access_key_id)
  check_string_or_secret(aws_secret_access_key)
  check_string_or_secret(aws_session_token, allow_null = TRUE)
  check_string(aws_service, allow_null = TRUE)
  check_string(aws_region, allow_null = TRUE)

  req_auth_sign(
    req,
    fun = auth_aws_sign,
    params = list(
      aws_access_key_id = aws_access_key_id,
      aws_secret_access_key = aws_secret_access_key,
      aws_session_token = aws_session_token,
      aws_service = aws_service,
      aws_region = aws_region
    ),
    # auth_aws_sign doesn't have anything to cache, but still need to provide
    # a cache argument because the req_auth_sign machinery expects it
    cache = cache_noop()
  )
}

auth_aws_sign <- function(
  req,
  aws_access_key_id,
  aws_secret_access_key,
  aws_session_token = NULL,
  aws_service = NULL,
  aws_region = NULL,
  cache
) {
  aws_access_key_id <- secrets_resolve(aws_access_key_id)
  aws_secret_access_key <- secrets_resolve(aws_secret_access_key)
  aws_session_token <- secrets_resolve(aws_session_token)

  current_time <- Sys.time()

  # Hash the exact bytes that req_prepare() gave to curl
  type <- req_get_body_type(req)
  body <- switch(
    type,
    empty = raw(),
    json = ,
    form = req$options$postfields,
    cli::cli_abort(
      "Unsupported body type: {type}",
      call = quote(req_auth_aws_v4())
    )
  )
  body_sha256 <- as.character(openssl::sha256(body))

  # We begin by adding some necessary headers that must be added before
  # canoncalization even thought they aren't documented until later
  req <- req_aws_headers(
    req,
    current_time = current_time,
    aws_session_token = aws_session_token,
    body_sha256 = body_sha256
  )

  signature <- aws_v4_signature(
    method = req_get_method(req),
    url = req$url,
    headers = as.list(req_get_headers(req, "reveal")),
    body_sha256 = body_sha256,
    current_time = current_time,
    aws_service = aws_service,
    aws_region = aws_region,
    aws_access_key_id = aws_access_key_id,
    aws_secret_access_key = aws_secret_access_key
  )
  req_headers(req, Authorization = signature$Authorization)
}


req_aws_headers <- function(req, current_time, aws_session_token, body_sha256) {
  RequestDateTime <- format(current_time, "%Y%m%dT%H%M%SZ", tz = "UTC")

  req_headers(
    req,
    "x-amz-date" = RequestDateTime,
    "x-amz-security-token" = aws_session_token,
    .redact = "x-amz-security-token"
  )
}

# https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html
aws_v4_signature <- function(
  method,
  url,
  headers,
  body_sha256,
  aws_access_key_id,
  aws_secret_access_key,
  current_time = Sys.time(),
  aws_service = NULL,
  aws_region = NULL
) {
  parsed_url <- url_parse(url)

  if (is.null(aws_service) || is.null(aws_region)) {
    host <- strsplit(parsed_url$hostname, ".", fixed = TRUE)[[1]]
    aws_service <- aws_service %||%
      strsplit(host[[1]], "-", fixed = TRUE)[[1]][[1]]
    aws_region <- aws_region %||% host[[2]]
  }

  # S3 requires a single encoding pass; other services encode existing escapes.
  if (aws_service == "s3") {
    path <- parsed_url$path
  } else {
    path <- curl::curl_parse_url(url, decode = FALSE)$path
  }

  # 1. Create a canonical request
  # https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html#create-canonical-request
  HTTPMethod <- method
  CanonicalURI <- aws_escape_path(path)

  if (length(parsed_url$query) == 0) {
    CanonicalQueryString <- ""
  } else {
    query_names <- curl::curl_escape(names(parsed_url$query))
    query_vals <- curl::curl_escape(unlist(parsed_url$query, use.names = FALSE))
    ord <- order_c_locale(query_names, query_vals)
    CanonicalQueryString <- paste0(
      query_names[ord],
      "=",
      query_vals[ord],
      collapse = "&"
    )
  }

  headers$host <- parsed_url$hostname
  names(headers) <- tolower(names(headers))
  headers <- headers[order_c_locale(names(headers))]
  headers[] <- trimws(headers)
  headers[] <- gsub(" {2,}", " ", headers)
  CanonicalHeaders <- paste0(names(headers), ":", headers, "\n", collapse = "")
  SignedHeaders <- paste0(names(headers), collapse = ";")

  CanonicalRequest <- paste_c(
    c(HTTPMethod, "\n"),
    c(CanonicalURI, "\n"),
    c(CanonicalQueryString, "\n"),
    c(CanonicalHeaders, "\n"),
    c(SignedHeaders, "\n"),
    body_sha256
  )
  # 2. Create the hash of the canonical request
  # https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html
  HashedCanonicalRequest <- openssl::sha256(CanonicalRequest)

  # 3. Create the string to sign
  # https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html#create-string-to-sign

  Algorithm <- "AWS4-HMAC-SHA256"
  RequestDateTime <- format(current_time, "%Y%m%dT%H%M%SZ", tz = "UTC")
  Date <- format(current_time, "%Y%m%d", tz = "UTC")
  CredentialScope <- file.path(Date, aws_region, aws_service, "aws4_request")

  string_to_sign <- paste_c(
    c(Algorithm, "\n"),
    c(RequestDateTime, "\n"),
    c(CredentialScope, "\n"),
    HashedCanonicalRequest
  )

  # 4. Derive a signing key
  # https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html#derive-signing-key

  DateKey <- hmac_sha256(paste0("AWS4", aws_secret_access_key), Date)
  DateRegionKey <- hmac_sha256(DateKey, aws_region)
  DateRegionServiceKey <- hmac_sha256(DateRegionKey, aws_service)
  SigningKey <- hmac_sha256(DateRegionServiceKey, "aws4_request")

  # 5. Calculate signature
  # https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html#calculate-signature

  signature <- hmac_sha256(SigningKey, string_to_sign)
  signature <- paste0(as.character(signature), collapse = "")

  # 6. Add the signature to the request
  # https://docs.aws.amazon.com/IAM/latest/UserGuide/reference_sigv-create-signed-request.html#calculate-signature
  credential <- file.path(aws_access_key_id, CredentialScope)

  Authorization <- paste_c(
    c(Algorithm, " "),
    c("Credential=", credential, ","),
    c("SignedHeaders=", SignedHeaders, ","),
    c("Signature=", signature)
  )

  list(
    CanonicalRequest = CanonicalRequest,
    string_to_sign = string_to_sign,
    SigningKey = SigningKey,
    Authorization = Authorization
  )
}

aws_escape_path <- function(path) {
  path <- path %||% "/"
  segments <- strsplit(path, "/", fixed = TRUE)[[1]]
  out <- paste(curl::curl_escape(segments), collapse = "/")

  if (grepl("/$", path)) {
    out <- paste0(out, "/")
  }

  out
}

# Sort in C locale (by code point / byte order), ignoring system collation
# settings (LC_COLLATE) as required by AWS SigV4.
order_c_locale <- function(...) {
  order(..., method = "radix")
}

hmac_sha256 <- function(key, value) {
  openssl::sha256(charToRaw(value), key)
}

has_paws_credentials <- function() {
  tryCatch(
    {
      paws.common::locate_credentials()
      TRUE
    },
    error = function(e) {
      FALSE
    }
  )
}
