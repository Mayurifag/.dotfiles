# Web Access

## Tool Choice

- Use direct HTTP or a service-specific CLI when sufficient. For GitHub, follow the global `gh` rule.
- Gathering evidence or comparing sources -> `research.md`.
- Before browser use, including fallbacks -> `web-access/browser.md`. Use OpenCode Browse in Helium.
- Access my everyday profile only through the paired Browse extension. Never extract browser credentials or session
  tokens, copy profiles, export browser state or connect a separate debugger to my browser.
- Before any Taobao, Tmall or JD access, or shopping research for these sites -> `web-access/china-shopping.md`.
- Sign-in or website account data -> `web-access/accounts.md`.

## Link Cleaning

- For browser navigation within Taobao/Tmall or within JD, `web-access/china-shopping.md` overrides the
  URL cleaning, direct navigation and `Referer` rules below. They still apply to outbound links and shared URLs.
- Before opening or sharing links, strip known tracking and marketing tags from displayed URLs and targets, including
  citations. Preserve functional parameters and fragments. Never rewrite signed links. Omit tracked links without
  a working clean version unless requested.
- For unfamiliar URL tags, check the site or consult the [ClearURLs rules](https://rules2.clearurls.xyz/data.min.json)
  and [AdGuard URL Tracking filter](https://filters.adtidy.org/extension/ublock/filters/17.txt). Match the domain and
  respect rule exceptions. Do not guess or submit private URLs to online cleaners.
- Open clean destinations directly, not via tracking redirects or outbound clicks. Omit `Referer` on direct HTTP requests.
  For in-page `fetch`, set `referrerPolicy: "no-referrer"`. Direct navigation does not suppress
  referrers from requests that the page itself makes.
- Do not add AI-use identifiers to URLs, headers, or forms. If a required step cannot avoid sending a `Referer` header
  or disclosing AI use, ask before proceeding.
