# Web Access

## Tool Choice

- Use direct HTTP or a service-specific CLI when sufficient. For GitHub, follow the global `gh` rule.
- Gathering evidence or comparing sources -> `research.md`.
- Never attach to the user's regular browser profile, extract browser credentials or session tokens, export browser
  state or sync an agent profile.
- Before choosing or using a browser, including fallbacks -> `web-access/browser.md`.
- Sign-in, persistent profiles, imports or website account data -> `web-access/accounts.md`.

## Link Cleaning

- Before opening or sharing links, strip known tracking and marketing tags from displayed URLs and targets, including
  citations. Preserve functional parameters and fragments. Never rewrite signed links. Omit tracked links without
  a working clean version unless requested.
- For unfamiliar URL tags, check the site or consult the [ClearURLs rules](https://rules2.clearurls.xyz/data.min.json)
  and [AdGuard URL Tracking filter](https://filters.adtidy.org/extension/ublock/filters/17.txt). Match the domain and
  respect rule exceptions. Do not guess or submit private URLs to online cleaners.
- Open clean destinations directly, not via tracking redirects or outbound clicks. Omit `Referer` on direct HTTP requests.
  For browser `fetch` and `page.fetch`, set `referrerPolicy: "no-referrer"`. Direct navigation does not suppress
  referrers from requests that the page itself makes.
- Do not add AI-use identifiers to URLs, headers, or forms. If a required step cannot avoid sending a `Referer` header
  or disclosing AI use, ask before proceeding.
