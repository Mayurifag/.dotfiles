# Apple Shortcuts

The iCloud Shortcuts library holds the live copies. Use the Mac to manage them. Keep changes scoped to the
requested shortcuts. Deleting a shortcut removes it and its triggers across synced devices. Do not retain
backups or exported files unless requested.

## Find the current version

- Run `shortcuts list --show-identifiers` and `shortcuts list --folders`. Match the name and ID again before
  replacing or deleting. Check callers, triggers and conflicts. The Mac's run counts do not measure iPhone use.
- If the CLI cannot reach its helper, check `launchctl print gui/$(id -u)/com.apple.siriactionsd`.
  Keep this service enabled in the Mac debloat settings. Siri voice control can stay off.
- If devices disagree, check the Apple Account, Shortcuts → Settings → General → iCloud Sync **and**
  System Settings → Apple Account → iCloud → See All → Shortcuts. Check both switches on the iPhone too.
- Read only relevant fields. `~/Library/Shortcuts/Shortcuts.sqlite` is a private macOS schema. Open it read-only
  and check the schema before adapting queries. Never write to the database. Actions can contain credentials.
  Keep network names, VPN descriptors, identifiers and signed files out of the public repository.

## BariStore

Read `~/airules/chezmoi.md`. In the chezmoi source, `ios/shortcuts/baristore.py` defines the two workflows
and their a-Shell commands. `workflow.py` handles plist actions, references, comparison and signing.
`chezmoi apply` does not install shortcuts. Other shortcuts live only in iCloud.

- **BariStore Home Refresh** (`home`): joining the saved 5 GHz network or connecting a charger starts a check.
  Require both the exact Wi-Fi name and active charging before connecting the loopback VPN and again after the wait.
  Use the Wi-Fi trigger and VPN action in the live copy for the private settings. Keep the a-Shell intent identifiers
  and descriptor together, even though the long action identifier includes `mini`.
- Allow one **successful** refresh per local calendar day. Check `baristore_last_success.txt` before VPN setup.
  Run `baristore refresh --progress` with Execute Long Command. Disconnect the VPN after the command returns.
  Only `STATUS: COMPLETED` records today's date. Stay silent on success and skipped checks. Notify on failure
  and allow another eligible connection to retry. Do not restore the retired Smart Refresh automation.
- **BariStore Expiry Alerts** (`expiry`): daily at 10:00 local time, independent of charging and Wi-Fi.
  Read `installed.json` under `$BARISTORE_HOME` or `~/Documents/.baristore` on the iPhone. Use each app's
  `expires` timestamp, rounding remaining days up. Alert at 5, 3 and 1 days. `baristore_expiry_notices.json`
  suppresses repeats for the same bundle, expiry and threshold. Both state files are relative to the
  a-Shell Shortcuts working directory. Keep each command on one line.

## Change and verify

1. From `chezmoi source-path`, run `python3 -B ios/shortcuts/baristore.py` before editing. It compares actions
   and triggers, ignoring generated IDs. Differences use one-based positions. Reconcile phone edits first.
   The builder needs the existing synced copy; it does not restore a deleted shortcut.
2. Edit the source. Run `make ci` and exercise changed branches with temporary data. Never run a live refresh
   to test the editor. Check skips, retries, the date boundary and repeat alerts when relevant.
3. Sign only the changed workflow. Replace `home` with `expiry` for alerts. Signing reports differences but
   does not import. Keep the signed file private; it can include contact information.

   ~~~sh
   out=$(mktemp -d)
   python3 -B ios/shortcuts/baristore.py home --sign-into "$out"
   ~~~

4. For requested live changes, use Shortcuts on macOS. Follow `~/airules/ui-testing.md` and
   `~/airules/macos-permissions.md` before UI automation. Open the signed file with Shortcuts, verify the name,
   then choose Replace for that shortcut or Add Shortcut for a new one. Check for duplicates. Mac editors can show
   iPhone actions as Unknown Action. Do not save over them or replace a missing action with a guess.
5. Recheck IDs, actions and triggers after sync. Repeat the comparison. Remove temporary files and verify cleanup.
   For deletion, verify the exact selection in All Shortcuts (`AXList library.grid` → `AXSelectedChildren`),
   then Edit → Delete. Check the confirmation and the resulting list. AppleScript can return success without deleting.
6. The iPhone controls automation enablement and permissions. Synced triggers can arrive disabled. Verify them
   in Shortcuts → Automation on the phone, including Run Immediately and locked-device access where applicable.
   Ask for a device check when necessary. Report Mac verification separately from iPhone execution.
