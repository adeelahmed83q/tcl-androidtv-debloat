# TCL Android TV Debloat

A one-click Windows tool that makes TCL Android TVs faster and cleaner. It turns off TCL telemetry, promotional
apps and recommendation feeds, and tunes a few system settings.

- **No root.** Uses Android's own debugging tools over your home Wi-Fi.
- **Nothing is deleted.** Apps are only disabled and can be turned back on at any time.
- **Built-in undo.** Restore individual apps or reverse everything from the same menu.

---

## What you need

- A **Windows 10 or 11** PC
- A **TCL TV running Android TV**, connected to the **same Wi-Fi/network** as the PC (see [Compatibility](#compatibility))
- About **5 minutes**

The tool downloads Google's official adb (Android SDK Platform-Tools) automatically if it isn't installed.

---

## Step-by-step

### Step 1: Turn on USB debugging on the TV (one time)

1. Open **Settings → Device Preferences → About**.
2. Select **Build** seven times until you see *"You are now a developer"*.
3. Go back to **Settings → Device Preferences → Developer options** and turn on **USB debugging**.
   If there is also a **Network debugging** or **ADB over network** option, turn it on too.
4. Note the TV's IP address under **Settings → Network → your Wi-Fi network** (for example `192.168.1.45`).

> Menu names vary slightly between TCL models. If you can't find *About*, look under *System*.

### Step 2: Download and start the tool

1. [**Download the ZIP**](https://github.com/adeelahmed83q/tcl-androidtv-debloat/archive/refs/heads/main.zip) and extract it.
2. Double-click **`TV-Debloat.bat`**.
3. If Windows shows *"Windows protected your PC"*, select **More info → Run anyway**.
   This appears for any script downloaded from the internet. `TV-Debloat.bat` is plain text, so you can open it
   in Notepad and read it first.

On the first run the tool downloads adb, which takes a few seconds.

### Step 3: Connect to the TV

1. Type the TV's IP address and press **Enter**.
2. The TV shows **Allow USB debugging?**. Select **Always allow from this computer**, then **OK**.
3. Press any key on the PC. You'll see something like:

```
 Connected: TCL BeyondTV, Android 11
 First run: the TV's app list and settings were backed up to the reports folder.
```

### Step 4: Choose an option

```
 ======================================================
   1  Recommended clean-up      safe, one step
   2  Optional apps             confirm each one
   3  Restore selected apps     choose from a list
   4  Restore all changes       full undo
   5  Memory status
   Q  Quit
 ======================================================
```

**Most people only need option 1.** It takes about 20 seconds:

```
    [disabled] TCL analytics and telemetry
    [disabled] TCL promotional notifications
    [skipped]  Retail demo sticker - not installed on this TV
    ...
```

### Step 5: Finish

1. Press **Q**. The tool offers to turn USB debugging off on the TV. Press **Y**.
2. **Restart the TV.**
3. Check that the Home button, HDMI inputs, remote, sound, Wi-Fi, Netflix, YouTube and the on-screen keyboard
   all work.

---

## What each option does

| Option | What happens |
|---|---|
| **1. Recommended clean-up** | Disables 16 apps that are safe to turn off: TCL analytics, promotional and message apps, the TCL Channel feed, home-screen recommendation rows, Play auto-installs, Play Games, TalkBack and others. Also makes animations faster (0.5x), turns off background Wi-Fi scanning and clears app caches. |
| **2. Optional apps** | Asks about each app one by one: TCL Home tiles, YouTube Music, Prime Video, TCL Browser, Miracast, T-Cast, Google voice search, TCL Media Center, Chromecast built-in. Answer **Y** only for apps you never use. |
| **3. Restore selected apps** | Lists every disabled app on the TV with a number. Type one or more numbers (e.g. `1 4 7`) to turn them back on. Works for apps disabled by any tool. |
| **4. Restore all changes** | Turns everything back on and restores the TV's original settings, using the backup made on first run. Apps that TCL ships disabled from the factory are left as they were. |
| **5. Memory status** | Shows total and available RAM in MB. |

Every package and its purpose is listed in [`docs/packages.md`](docs/packages.md).

---

## Before you choose option 2

- **Chromecast built-in** is also needed by the **Ambient screensaver**. If you disable it, phone casting stops
  and Ambient Mode shows a black screen.
- **Google voice search** powers the **microphone button** on the remote.
- **TCL Media Center** plays videos from USB drives. Disable it only if you use another player, such as VLC.

---

## Running it again

- Turn USB debugging back on, then double-click `TV-Debloat.bat`.
- Your last IP address is offered as the default. Press **Enter** to keep it or type a new one.
- After a TCL firmware update, some apps may come back. Run option 1 again.

---

## Safety

- Apps are disabled with `pm disable-user --user 0`. They stay installed and survive restarts until restored.
- The tool detects the TV's **active home screen and keyboard** and never disables them.
- HDMI/TV inputs, the remote, Bluetooth, Google Play services and system updates are never touched.
- The app list, your settings backup and a log of every change are saved in the `reports` folder on your PC.
  Your TV's IP is saved in `config.local.bat`. Nothing is uploaded anywhere.

---

## Troubleshooting

| Problem | Solution |
|---|---|
| *Windows protected your PC* | Select **More info → Run anyway**. |
| *Could not connect* | Make sure the TV is on, both devices use the same network, USB debugging is on and the IP is correct. Turn on **Network debugging** / **ADB over network** if your TV has it. |
| The TV never asks *Allow USB debugging* | Turn USB debugging off and on again on the TV, then rerun the tool. |
| The TV's IP address changed | Type the new IP when the tool asks. |
| adb download fails | Download [SDK Platform-Tools for Windows](https://developer.android.com/tools/releases/platform-tools), extract it into the tool's folder, and run the tool again. |
| Something stopped working | Use option **3** to restore the related app, or option **4** to restore everything. Then restart the TV. Please also [report the problem](https://github.com/adeelahmed83q/tcl-androidtv-debloat/issues/new?template=bug-report.yml) so the lists can be fixed. |

---

## Compatibility

| TV | Status |
|---|---|
| TCL Android TV, Android 9–11 | **Tested** on TCL `BeyondTV`, Android 11 (TV+ OS 5.2) |
| TCL Google TV (2021 and later) | Partly. TCL apps are handled; missing items are skipped. Android 12+ models that require wireless-debugging pairing codes are not supported yet. |
| Other Android TV brands | Only the speed settings apply. TCL apps are skipped. |
| TCL Roku TV, Fire TV Edition, Linux-based TVs | Not supported |

Apps that aren't on your TV are skipped automatically, so running the tool on a different model is harmless.
If it works on your TV, please [report it here](https://github.com/adeelahmed83q/tcl-androidtv-debloat/issues/new?template=works-on-my-tv.yml)
so it can be added to this table.

---

## License

[MIT](LICENSE). Provided as is, without warranty. Not affiliated with TCL or Google.
