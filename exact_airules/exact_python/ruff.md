# Ruff Cache

- When you need to run Ruff without writing a cache, pass `--no-cache` directly or set `RUFF_NO_CACHE=true` for a wrapper
  such as `make ci`. Do not use `RUFF_NO_CACHE=1`: Ruff expects `true` or `false`.
