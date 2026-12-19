# Telegram Notifications

- KeePassXC URL `https://telegram-notification-bot.invalid/` stores the raw Bot API token in the password field; the
  username field identifies the bot.
- Destination entry: `https://telegram-notifications.invalid/`. Its password field is JSON with `chat_id`,
  `channel_title`, `channel_link`, `owner_user_id`, `bot_username`, and `bot_entry_url`. Load and check it before
  sending.
- Configure only requested sources and events; do not enable notifications for every agent task by default.
- Prefer built-in Telegram integrations when they meet the credential-storage requirement. Ask before copying tokens
  into another service's secret store. Otherwise use the Telegram Bot API; outbound alerts need no webhook or daemon.
- Send alerts with Bot API `sendMessage` over HTTPS. Build token-bearing URLs only inside the process; sanitize network
  errors because they can contain the token. Use the account API for account management, not routine bot alerts.
- Give the bot only posting permission; Telegram also grants the implicit `other` management flag. Do not grant
  member-management or other optional admin rights.
- Keep alerts short and identify the source and event. Exclude secrets and sensitive payloads: Telegram bot messages are
  not end-to-end encrypted. Verify new integrations with one clearly labeled, silent test alert to the confirmed
  channel.
