# Telegram

- Read `~/airules/passwords.md` before accessing credentials. Keep credentials and private account, bot, and channel
  metadata in KeePassXC; rules contain only lookup URLs and field schemas. Load values into memory, not plaintext files,
  command arguments, or environment variables. Do not print identifiers or links unless the user requests them.
- Check the account access below before asking the user to perform Telegram setup manually. Use it for requested
  Telegram tasks, including creating channels and managing bots through the verified `@BotFather` account.
- KeePassXC matches Telegram URLs broadly. Use the unique lookup URLs in these rules, not `t.me` or `telegram.org`. These
  `.invalid` URLs identify vault entries, not network endpoints. Require exactly one match for each lookup.
- Notification channels, bots, integrations, or alerts -> `telegram/notifications.md`.

## Secondary Account and Telethon

- KeePassXC URL: `https://telegram-twink.invalid/`. The password field contains JSON with `api_id`, `api_hash`,
  `session_string`, `user_id`, and `username`. The session grants account access; treat it as a password.
- Use the existing `~/Code/telegram_media_downloader/.venv/bin/python` runtime (`.venv/Scripts/python.exe` on Windows).
  It provides Telethon. Run one-off scripts with `-B` to avoid bytecode artifacts; no always-on client is needed.
- Capture `kpxc-cli show <URL> -j -p` inside the script, never directly into tool output. Decode its successive JSON
  objects, require one entry, and parse its `password` as JSON. Keep all credential values in process memory.
- Construct `TelegramClient(StringSession(session_string), api_id, api_hash)`, importing `StringSession` from
  `telethon.sessions`. Use `connect()`, then `get_me()` and require its ID to match the vault's `user_id` before reading
  or changing data. Do not use `start()` to trigger interactive login. Always `disconnect()` in `finally`; never
  `log_out()` the shared session.
- Set `receive_updates=False` unless the task needs updates, such as a BotFather conversation. String sessions do not
  retain entity caches between runs: resolve usernames or load the requested entity through `iter_dialogs()` for numeric
  IDs.
- Never create plaintext `.session` files or export the session to arguments, environment variables, or logs. Do not
  access or change the downloader's legacy `config.yaml` or `.session` for general account tasks.
- If authorization expires, stop and arrange direct user authentication; never ask for login codes or 2FA passwords in
  chat. Respect Telegram rate limits. Restrict reads and changes to the user's request.
