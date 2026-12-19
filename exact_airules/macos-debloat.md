# mac-os-debloat

- Check `launchctl print system/io.github.oleksandrkrupko.debloat` for the daemon. Under
  `/Library/Application Support/mac-os-debloat`, `persist.json` lists saved overrides and `last-run.json` reports the
  last run. Confirm live overrides with `launchctl print-disabled`.
- Do not run that directory's `debloat` binary to inspect it. In v0.14.1 it reapplies saved overrides even with
  `--status`. Keep SIP and security services on; use supported System Settings controls first.
