# Setup Scripts

- Sources -> `.chezmoiscripts/{posix,macos,linux,windows}/`; `run_once_`/`run_after_` run during `chezmoi apply`.
- Put `one-off` in the filename of a new temporary script. Do not mark setup that new hosts still need.
- Do not edit or rename an existing script just to mark it. The change can make it run again.
- Before removal, follow the live-state and one-off verification rules in `~/airules/chezmoi.md`.
