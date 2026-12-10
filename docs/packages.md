# Package reference

Package names were collected from a TCL `BeyondTV` running Android 11 (TV+ OS 5.2). Packages that are not installed
on a given TV are skipped automatically.

## Option 1: Recommended clean-up
| Package | Description |
|---|---|
| `com.tcl.bi` | TCL analytics and telemetry |
| `com.tcl.messagebox` | TCL promotional notifications |
| `com.tcl.overseasappshow` | TCL app showcase and promotions |
| `com.tcl.esticker` | Retail demo sticker |
| `com.tcl.usercenter` | TCL account centre |
| `com.tcl.notereminder` | TCL reminder app |
| `android.autoinstalls.config.tcl.device` | Play auto-install service, re-installs bloatware |
| `com.google.android.feedback` | Google feedback reporter |
| `com.google.android.play.games` | Google Play Games |
| `com.android.printspooler` | Print service |
| `com.tcl.waterfall.overseas` | TCL Channel content feed |
| `com.google.android.tvrecommendations` | Home screen recommendation rows |
| `com.tcl.copydatatotv` | Copy Data to TV |
| `com.google.android.marvin.talkback` | TalkBack screen reader |
| `com.google.android.syncadapters.calendar` | Google Calendar sync |
| `com.android.wallpaper.livepicker` | Live wallpaper picker |

Option 1 also sets animation scales to 0.5x, turns off background Wi-Fi scanning (`wifi_scan_always_enabled`) and
clears app caches. The original values are saved on first run and restored by option 4.

## Option 2: Optional apps
Each app is confirmed individually.

| Package | Description |
|---|---|
| `com.tcl.tv.tclhome_master` | TCL Home app - the TCL tiles |
| `com.tcl.tv.tclhome_passive` | TCL Home background service |
| `com.google.android.youtube.tvmusic` | YouTube Music |
| `com.amazon.amazonvideo.livingroom` | Prime Video |
| `com.tcl.browser` | TCL Browser |
| `com.tcl.miracast` | Screen mirroring - Miracast |
| `com.tcl.MultiScreenInteraction_TV` | T-Cast phone link |
| `com.google.android.katniss` | Google voice search - the remote's mic button will stop working |
| `com.tcl.ui_mediaCenter` | TCL Media Center - USB video player, use VLC instead |
| `com.google.android.apps.mediashell` | Chromecast built-in - phone casting AND the Ambient screensaver will stop working |

## Never disabled
- The TV's active home screen and keyboard (detected automatically)
- `android`, `com.tvos`, `com.android.systemui`, `com.android.tv.settings`, `com.tcl.settings`
- TV inputs: `com.tcl.tv`, `com.tcl.tvinput`, `com.android.providers.tv`, `com.tcl.systemserver`, `com.tcl.providers.config`
- Remote and Bluetooth: `com.tcl.keycustomfunctionservice`, `com.tcl.autopair`, `com.google.android.tv.remote.service`, `com.android.bluetooth`, `com.android.inputdevices`
- Google services: `com.google.android.gms`, `com.google.android.gsf`, `com.android.vending`, `com.google.android.webview`, `com.google.android.packageinstaller`, `com.google.android.permissioncontroller`
- `com.android.location.fused` (disabling it is reported to cause boot loops)
- Network, Wi-Fi and setup packages
- `com.tcl.xian.StartandroidService` (device authentication), `com.tcl.partnercustomizer`
- `com.google.android.backdrop` (Ambient screensaver), `com.tcl.guard`, `com.tcl.versionUpdateApp` (system updates)
