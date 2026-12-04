# decrypting with the wrong key gives informative error

    Code
      secret_decrypt(enc, key2)
    Condition
      Error in `secret_decrypt()`:
      ! Failed to decrypt secret.
      i Is `key` correct?
    Code
      secret_read_rds(path, key2)
    Condition
      Error in `secret_read_rds()`:
      ! Failed to decrypt secret.
      i Is `key` correct?

# can coerce to a key

    Code
      as_key("ENVVAR_THAT_DOESNT_EXIST")
    Condition
      Error:
      ! Can't find env var `ENVVAR_THAT_DOESNT_EXIST`.
    Code
      as_key(1)
    Condition
      Error:
      ! `key` must be a raw vector containing the key, a string giving the name of an env var, or a string wrapped in `I()` that contains the base64url encoded key.

