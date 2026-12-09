# OnePlus 15 clean install

Start with an unlocked bootloader and the recovery required by the target crDroid build.
Back up the phone and verify the backup before formatting data. Formatting erases internal storage.

## Recovery and first boot

1. Run `adb devices -l`, identify the phone, then run `adb -s SERIAL reboot recovery`.
2. Follow the build's clean-install instructions for matching firmware, recovery images, and **Factory Reset > Format data**.
3. Select **Apply Update > Apply from ADB**. Run `adb -s SERIAL sideload ROM.zip` with the matching crDroid ZIP.
4. For Play Store support, follow the build's recovery instructions to sideload the compatible NikGapps Core ZIP
   before the first system boot. Select **Reboot system now**.

## System preferences

Enable USB debugging and authorize the computer. Run `android-preferences SERIAL` with the serial from `adb devices -l`.
The script sets dark mode, 0.5× animations, lock-screen privacy, and background scanning preferences.
It mutes touch, dial-pad, lock, and charging sounds. It keeps the screen awake on USB power for wired ADB.
Press the power button to lock manually. After unplugging, the screen turns off after 1 minute of inactivity.

- Set the Android interface to **English (United States)**.
- In **Developer options > Smallest width**, enter **500 dp**.

## Apps

- Unlock the phone and sign in to Play Store. From the dotfiles repository, run `install/android/android-install-apps SERIAL`.
  To use one source, add `--source play` or `--source github`.
- Google Play: `install/android/google-play.txt`. The script skips installed packages and supports English
  and Russian Install buttons.
- GitHub: `install/android/github.txt` holds package IDs, original release URLs, and optional APK filename
  filters. On first use the script uses `gh` to download ObtainX at its recorded tag and checks the APK digest.
  Confirm the batch import in ObtainX. Use its Apps tab to install missing apps or update existing ones.
  ObtainX tracks its own updates and each app's stable upstream releases; the original tags do not pin later updates.
- When installing an app, add it to the list for its actual source. Exclude bundled apps and automatic dependencies.
- Local APK: restore X xLite separately from the other apps if needed. Play Protect flagged the previously used build.
- LocalSend: use the system theme and save to Downloads. Turn off animations, automatic acceptance (including
  favorites), transfer history, and gallery saving.

### OpenCloud after a clean flash

1. Sign in to the same server as the desktop client. Confirm that the remote file list appears.
2. Open the main KeePass database’s **⋮** menu and select **Set as available offline**. Skip the `.old.kdbx` backup.
3. Open **Offline** and confirm that the main database appears there. Leave automatic photo and video uploads off.
4. In KeePass2Android, select **Open file > System file picker > OpenCloud**. Select the same database so OpenCloud
   handles sync. Enter the master password on the phone for the first unlock.
5. Enroll a fingerprint in Android. In KeePass2Android **Settings > Database > Biometric unlock**, select full unlock.
   Under **Settings > Application > QuickUnlock**, turn off **Enable by default**. Reopen the fully locked database
   and test fingerprint unlock.
6. Select KeePass2Android as the Android Autofill service. Keep its notifications off.
