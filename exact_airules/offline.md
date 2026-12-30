# Restore internet access

- Start with `python -I "$HOME/.local/bin/netcheck"`. It checks local state and contacts Apple's HTTP portal test,
  example.com and ChatGPT without following redirects. It prints no page content, addresses or credentials.
  In a fresh OpenCode session, `/offline` runs the same check with `local/tiny-local`. If the service cannot start,
  use the terminal check alone. Do not download tools while offline.
- Ask what changed only if needed. Compare another device on the same network or this machine on a hotspot.
  Check Wi-Fi association, the active interface, DHCP and the default route first. A 169.254 address suggests a
  missing IPv4 lease. Check IPv6 too. Reconnect or renew the affected lease only when safe for the current session.
- At a hotel, check for a captive portal before changing DNS. A redirect, unexpected page or HTTP 511 is a clue.
  Ask the user to verify the network and complete sign-in or accept terms in the system Wi-Fi prompt. Do not
  follow untrusted links automatically, enter credentials, bypass TLS checks or install certificates.
- For proxy issues, load `sing-box.md` and the local `proxies-cfg` instructions. Record whether the service is
  running and its original mode. Distinguish application proxy settings from transparent routing. A synthetic
  DNS answer can be normal. Check the system clock on TLS errors. HTTP 401 or 403 shows a response, not a DNS outage.
- Travel mode can hide hotel sign-in. Switching to normal or stopping the tunnel can expose traffic. Explain that
  risk and get approval first. Check how to restore service offline before any change. Prefer `make normal` for
  sign-in if needed. Restore the original mode afterward. If UDP alone fails, consider `make travel-tcp`.
  `make restart` preserves the mode but may fetch subscriptions. Avoid repeated retries. Never print generated
  configs, raw logs or secrets. Do not edit runtime files.
- For a repair request, make the smallest safe, reversible fix supported by evidence. Do not disconnect a remote
  session. Verify normal DNS, HTTPS and the affected app after each change. Undo ineffective changes. Report the
  remaining failure and any mode change. Never execute commands invented by the local model.
