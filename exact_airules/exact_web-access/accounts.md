# Signed-in Browsing and Website Account Data

- Follow `web-access.md` for requests and `web-access/browser.md` before browser use.
- When a requested or task-specific workflow uses the shared `agent-browser` profile, use
  `~/.agent-browser/profiles/personal-maps` only when the task needs account access. Open it with
  `agent-browser --session personal-maps --profile <absolute-profile-path>`.
- When a task requires sign-in, sign in for the user. Check the site's sign-in options before handing off,
  even if KeePassXC has no entry for the site. Try the site's official Google or other single sign-on option
  when you can identify the intended account. Use an existing session or approved credentials. Follow
  `~/airules/passwords.md` for credentials and TOTP. Use repository credentials when available.
  Ask only if the account is unclear, the flow needs approval or user presence, or no safe sign-in path remains.
- Do not rely on Google sign-in in Chrome for Testing. Google can reject that browser before the password step.
  If Google sign-in is required, use a supported browser in an isolated session.
- Use the shared profile for one task at a time. Close task tabs and the browser when done; keep the profile on disk so
  logins can persist. Using the profile does not authorize account changes beyond the user's request.
- Do not inspect or select ego(lite) profiles unless the user requests a particular profile.
- On explicit request, use ego(lite)'s built-in importer for the named source browser. Let the user approve Keychain
  access. If the source is not listed, sign in through ego(lite) instead of copying browser files.
- Verify the site and account before editing. Change only the data named in the request. Ask before deleting data,
  publishing, sending messages, sharing private data, changing access or security settings, or making purchases.
- When saving places in 2GIS, use the `<city> — планы` list for the place's city; do not use `Избранное`.
