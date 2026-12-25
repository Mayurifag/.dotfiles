# User.css

Load `~/airules/userjs-usercss.md`.

## Site coverage

- When creating a userstyle, check the site's own documentation or announcements for official mirrors. Include every
  confirmed official mirror in the style's URL rules. Exclude unofficial clones. Test the main site and each accessible
  mirror in Stylus. Report any mirror you could not verify.

## README

- When adding README feature descriptions, keep them concise and describe dark-theme features and CSS fixes. When adding
  installation instructions, keep them concise and link the raw UserCSS for Stylus.

## Browser Testing

- Require `stylusInstalled: true` in `browser-test --status`; verify styled page state via DOM/screenshots/computed
  styles, not source alone.
