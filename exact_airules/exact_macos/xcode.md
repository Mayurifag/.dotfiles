# Xcode on macOS

- Check `xcode-select -p`. Keep the global selection. For each command that needs full Xcode, prefix it with
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`. Verify the app path first.
- Check `xcodebuild -version` and `xcodebuild -checkFirstLaunchStatus`. Get explicit approval for any pending
  license before setup. Run `xcodebuild -license accept` if required, then `xcodebuild -runFirstLaunch` for
  pending components. Both commands can accept terms. Use the sudo tool for these two commands and set
  `DEVELOPER_DIR` inside the privileged command. Recheck the version and first-launch status.

## Pinky on iPhone

- Follow `~/airules/android/pinky.md` for Pinky startup and approvals. Check the iOS row of `pinkyctl devices`.
  A locked iPhone on Wi-Fi may need an unlock. If the phone is missing, check `xcrun devicectl list devices`
  and `launchctl print system/com.apple.usbmuxd` before changing services.
- If Apple rejects the developer disk image with status 94, compare the build Pinky reports with Xcode and
  `plutil -extract ProductBuildVersion raw -o - /Library/Developer/DeveloperDiskImages/iOS_DDI/version.plist`.
  An Xcode update can leave the old image installed until first launch. Complete setup above. If the image
  is still stale, run `xcrun devicectl manage ddis update` and check the build again.
- Verify that Pinky reports the image ready in `~/Library/Application Support/Pinky/pinky.log` and the iPhone
  leaves **Needs setup**. Filter out device identifiers. Report app control separately from a successful connection.
