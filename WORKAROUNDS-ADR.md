# Temporary workarounds

OpenCode plugin workarounds: [opencode-plugins](https://github.com/Mayurifag/opencode-plugins/blob/main/WORKAROUNDS-ADR.md).

## TypeScript language server fallback

- Location: `install/npmfile`, `typescript@6.0.3`.
- `typescript-language-server` 6.1.0 needs `tsserver.js` when the workspace has no compatible TypeScript installation.
  TypeScript 7.0.2 does not ship that file. Use TypeScript 6 globally and the project's own compiler for builds.
- Restore `typescript@latest` when `typescript-language-server --stdio` can initialize and return hover information
  in an empty workspace with the latest global TypeScript.
