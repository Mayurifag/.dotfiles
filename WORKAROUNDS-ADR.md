# Temporary workarounds

## Svelte language server provenance exception

- Location: `dot_config/mise/config.toml.tmpl`, `npm:svelte-language-server`.
- Svelte language server 0.18.6 needs both Svelte 4 and the Svelte 5 Prettier plugin. npm resolves the plugin against
  Svelte 4; mise isolates the dependencies correctly.
- The required `svelte@4.2.20` maintenance release lacks provenance, although the earlier Svelte 5.0.0 release has it.
  Registry signatures and the upstream tag's package metadata were verified; these do not prove source provenance.
- Remove the exact-version exception when the server no longer needs this release or its provenance becomes available.
  Verify installation without the exception and formatting for both Svelte 4 and Svelte 5.
