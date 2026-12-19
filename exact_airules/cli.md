# CLI

- Before using an unfamiliar CLI flag, JSON output field, config format, or environment variable, check its supported
  name and values in the installed tool’s help or a read-only listing. If help names an environment variable but does
  not list its accepted values, validate the value with one read-only invocation before running a batch check.
- If the help shows an optional value as `[=value]`, use `--flag=value` when supplying it.
