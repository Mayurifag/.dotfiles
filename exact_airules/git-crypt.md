# Encrypted Secrets (ejson / git-crypt only)

- Run `ejson encrypt <file>` before staging an edited `.ejson` file. Staging alone does not encrypt it.
- The global hooks in `~/.config/git/hooks/` are a fallback for covered files, not a general secret scanner.
  `pre-commit` encrypts detected plaintext ejson values in the index without changing the working file and rejects
  plaintext `git-crypt` blobs. `pre-push` checks covered files in the push range.
- `git-crypt`: GPG mode with the user's existing key, never symmetric. If requested but uninitialized, run
  `git-crypt init`, then `git-crypt add-gpg-user <key-id>` with the verified key. After cloning: `git-crypt unlock`;
  inspect with `git-crypt status -e`.
- Credentials may be used for requested tasks; never commit/push plaintext secrets. Refer to paths, key names, JSON
  paths, or validation errors rather than printing secret values in replies/logs/diagnostics.
