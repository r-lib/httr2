# Secrets system design review

Keep credential references in reusable requests, resolve them during preparation, and retain the original request in responses and errors. The [vignette](vignettes/articles/secrets.Rmd) should describe the guarantees at each of those boundaries.

## High priority

### Verbose output exposes body secrets

`req_verbose(body_req = TRUE)` prints the resolved request body. `req_perform(verbosity = 2)` and `verbosity = 3` enable this behavior. A local check confirmed that the debug callback prints a synthetic JSON credential in plaintext. Suppress wire body output when the request has body secrets, or show a separately rendered redacted preview. Require explicit opt-in to display the actual bytes. [Verbose callback](R/req-verbose.R#L65) · [Verbosity levels](R/req-perform.R#L239)

### A function can carry plaintext into a saved request

R serializes a closure's local environment, including bindings the function body never uses. A local check confirmed that serializing a request with a provider defined as `\() token` persisted the plaintext value of a local `token` binding. Show providers that fetch credentials from an external store when called, and use `secret_value()` for credentials already in memory. Scope the persistence guarantee to R serialization of the wrapper, which omitted the wrapped value in a local check. [Provider example](vignettes/articles/secrets.Rmd#L103) · [Weak-reference wrapper](R/secret-delayed.R#L45)

### AWS signing can hash a different body from the one sent

Request preparation renders JSON or form data for curl, then the AWS signer renders it again. A local check confirmed two calls to a body provider. If it returns a different value the second time, the signature covers different bytes from the upload. Render the body once per preparation and have the signer hash the exact bytes passed to curl. [Body preparation](R/req-body.R#L298) · [AWS signer](R/req-auth-aws.R#L80)

## Medium priority

### Redacted previews still retrieve credentials

The default modes of `req_dry_run()` and `httr2_translate()` both failed in a local check when a header provider errored. Translation also resolves body providers during preparation before producing the redacted command. A preview can therefore prompt for credentials or fail in a session that has none. Apply placeholders before preparation and display redacted signing fields without invoking credential providers. [Dry run](R/req-dry-run.R#L77) · [Translation](R/httr2-translate.R#L40)

### Development fixtures lack ciphertext authentication

The format stores an IV and AES-CTR ciphertext. Decryption returns plaintext or passes it to the RDS reader without an integrity check. Use a versioned authenticated format for new writes and retain a legacy read path for existing fixtures. [Encryption helpers](R/secret-encrypted.R#L167) · [RDS reader](R/secret-encrypted.R#L122)

## Documentation

Describe each guarantee explicitly. On-demand providers keep plaintext out of the request when they fetch it from an external store. `secret_value()` redacts supported displays and drops its wrapped value on serialization. Obfuscation hides recognizable strings from casual inspection, and anyone with the package can automate decoding. [On-demand secrets](vignettes/articles/secrets.Rmd#L48) · [Obfuscation](vignettes/articles/secrets.Rmd#L131)

The focused secrets suite passed all 51 expectations. Local checks used synthetic credentials.
