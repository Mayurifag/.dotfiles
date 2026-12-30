# Taobao, Tmall and JD

## Site Access

- Use one background tab for Taobao/Tmall and one for JD. Research both marketplaces in parallel, keeping
  requests within each marketplace sequential.
- Prefer the marketplace homepage, search box and product links. Within the same marketplace, let the browser
  carry the site's URL parameters and send its usual `Referer` without asking. Clean links before sharing them
  and preserve product and variant IDs.
- Reuse each OpenCode Browse tab in Helium for sign-in, searches and listings. Do not send separate HTTP
  requests to these sites or prefetch listings.
- Stop requests to the affected marketplace on an unexpected sign-out, security check, rate limit or search
  error. Treat Taobao and Tmall as one marketplace. Distinguish an error from a valid search with no matches.
  Leave verification to the user. Resume only after confirmation and a check of the current page. If the block
  persists, use the evidence already collected and report what remains unverified.

## Shopping

- First check specifications, independent reviews and Chinese search terms outside the marketplaces. Follow
  `recommendations.md` for feature preferences before searching. For generic items, use a focused visual search.
- Unless the user restricts the store, compare Taobao (including Tmall) and JD. Start with one targeted search
  per marketplace. Rank the results locally and open only promising listings. Expand only to fill a specific gap.
- Keep a temporary shortlist in memory. Group by model and variant across stores. Track listing and variant IDs,
  seller, price, photos, verified features and rejection reasons. Reuse these findings when preferences change.
  Reopen a listing only for missing or stale facts.
- Verify the exact variant, photos, seller, stock and price on the live listing. Compare the same quantity and
  condition, including known shipping and fees. Count only discounts the user can use. Flag unknown costs.
- Link directly to the cheapest verified suitable offer on Taobao, Tmall or JD. Preserve variant IDs. Follow
  `recommendations.md` when choosing alternatives. If one side is unverified, say so and avoid claiming a price
  advantage.
- On completion or failure, delete any task-created catalogs, images and other temporary files. Verify removal.
  Keep only requested deliverables.
