# macOS maintenance

## Homebrew setup

Run `make brew-packages` before the first `chezmoi apply` so the setup scripts can find the apps.
Homebrew disabled the casks for [AyuGram](https://github.com/AyuGram/AyuGramDesktop/releases),
[qView](https://github.com/jurplel/qView/releases), and the [GStreamer framework](https://gstreamer.freedesktop.org/download/#macos).
Use upstream installers if you need those apps. Edit the Brewfile directly: `brewfile` dumps the local inventory
and can bring back unavailable casks. Do not run `brew bundle cleanup --force`; it also removes unlisted packages.

If you are upgrading, check whether you need to
[retire Developer Cleanup](../install/MAINTENANCE.md#retire-the-old-developer-cleanup-job).

## Vicinae setup

The Vicinae cask is only available on Apple Silicon. Open Vicinae once to register its login item. Install Google
Translate, Hide All Apps, and Kill Process from the Vicinae store if you use their aliases or shortcuts.

For snippet expansion, allow Vicinae in **System Settings → Privacy & Security → Device Control and Data Access**
(**Accessibility** on macOS 27.3 and later). Verify by typing a snippet trigger in TextEdit.

For Quick AI, run `make mise-packages` to install Node and Codex, then run `codex login`. Vicinae uses `npx` to start
the Codex adapter if `codex-acp` is not installed. If Vicinae reports an invalid mise shim for `codex-acp`, run
`mise reshim` and open Quick AI again.

On a fresh setup, free `Option+Command+Space` in System Settings → Keyboard → Keyboard Shortcuts → Spotlight
for Quick AI. Change AltTab's default `Option+Tab` binding if you want that key to open Calendar instead.

## Dota 2 fan control

On `MacBookPro18,1`, [power-and-fans](https://github.com/Mayurifag/power-and-fans) adjusts both fans while Dota 2 runs.
When the game quits, macOS resumes automatic fan control.

Clone the repository once. Check the source against the [release](https://github.com/Mayurifag/power-and-fans/releases/tag/v0.2.0)
before installation. `status` builds the current source and reads the fan settings.
`install` installs or updates the system daemon as root. Run it explicitly after source changes.

~~~sh
gh repo clone Mayurifag/power-and-fans ~/Code/power-and-fans
git -C ~/Code/power-and-fans diff --exit-code v0.2.0 --
make -C ~/Code/power-and-fans status
make -C ~/Code/power-and-fans install
launchctl print system/local.dota-fans
~~~

To restore automatic control and remove the daemon, run `make -C ~/Code/power-and-fans uninstall`.

## SD card sleep protection

On macOS 27.0.1, the built-in SD reader dropped `/Volumes/sdcard` during hibernation resume before APFS could finish
pending transactions. Before macOS enters sleep, the [sleep guard](https://github.com/Mayurifag/sdcard-sleep-guard)
gracefully quits OpenCloud and requests a normal, non-forced unmount. It remounts the volume by its APFS UUID
after wake or a canceled idle-sleep request, and restarts OpenCloud only if it was running.
Other applications can prevent the normal unmount; the guard
never kills them or force-unmounts the card. If unmount fails, the guard requests a full volume flush. It acknowledges
each sleep notification after at most 20 seconds, even if preparation is incomplete, and holds no sleep-prevention
assertion.

Keep the guard for this storage setup. Reassess it if the storage changes or repeated sleep and hibernation tests show
that the volume stays mounted and retains completed writes without the guard.

The SD card setup script retries `launchctl bootstrap` once after a short delay. On macOS 27.0.1, reloading a
LaunchAgent immediately after unloading it returned error 5. A later attempt with the same plist and binary succeeded.
A failed retry stops the setup with an error.

## OpenCode Browse

The [npm manifest](../install/npmfile) installs `@opencode/browse`. Chezmoi configures the OpenCode MCP server.
Install the [Browse extension](https://opencode.ai/product/browse) in Helium. Run `browse pair` and enter the
one-time code in the extension. Verify Helium is connected with `browse status`. See the
[browser rules](../exact_airules/exact_web-access/browser.md).
