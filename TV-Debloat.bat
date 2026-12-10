@echo off
setlocal EnableDelayedExpansion
title TCL Android TV Debloat
set "HERE=%~dp0"
set "REP=%HERE%reports"
if not exist "%REP%" mkdir "%REP%"
set "LOG=%REP%\changes-log.txt"
echo.
echo  TCL Android TV Debloat
echo  No root required. Every change can be reversed from this menu.
echo.
call :getadb
if errorlevel 1 goto fail
if exist "%HERE%config.local.bat" call "%HERE%config.local.bat"
:askip
echo.
echo  Find the TV's IP address under: Settings - Network - your Wi-Fi network.
set "NEWIP="
if defined TV_IP set /p "NEWIP=  TV IP address [%TV_IP%] - press Enter to keep: "
if not defined TV_IP set /p "NEWIP=  TV IP address: "
if defined NEWIP set "TV_IP=%NEWIP%"
if not defined TV_IP goto askip
set "TV_IP=%TV_IP: =%"
> "%HERE%config.local.bat" echo set "TV_IP=%TV_IP%"
set "TV=%TV_IP%"
echo %TV%| find ":" >nul || set "TV=%TV%:5555"
echo  Connecting to %TV% ...
"%ADB%" disconnect %TV% >nul 2>&1
"%ADB%" connect %TV% >nul 2>&1
"%ADB%" -s %TV% get-state >nul 2>&1
if errorlevel 1 goto authwait
goto connected
:authwait
echo.
echo  Check the TV screen. If it shows Allow USB debugging, select Always allow and OK.
echo  Then press any key here to continue.
pause >nul
"%ADB%" connect %TV% >nul 2>&1
"%ADB%" -s %TV% get-state >nul 2>&1
if errorlevel 1 goto noconn
:connected
"%ADB%" -s %TV% shell getprop ro.product.brand > "%TEMP%\tvp1.txt" 2>nul
"%ADB%" -s %TV% shell getprop ro.product.model > "%TEMP%\tvp2.txt" 2>nul
"%ADB%" -s %TV% shell getprop ro.build.version.release > "%TEMP%\tvp3.txt" 2>nul
set "BRAND="
for /f "usebackq delims=" %%v in ("%TEMP%\tvp1.txt") do set "BRAND=%%v"
set "MODEL="
for /f "usebackq delims=" %%v in ("%TEMP%\tvp2.txt") do set "MODEL=%%v"
set "AVER="
for /f "usebackq delims=" %%v in ("%TEMP%\tvp3.txt") do set "AVER=%%v"
echo  Connected: %BRAND% %MODEL%, Android %AVER%
rem --- protect the active home screen and keyboard
"%ADB%" -s %TV% shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME > "%TEMP%\tvhome.txt" 2>nul
set "HOMEPKG="
for /f "tokens=1 delims=/" %%H in ('findstr /l /c:"/" "%TEMP%\tvhome.txt"') do set "HOMEPKG=%%H"
"%ADB%" -s %TV% shell settings get secure default_input_method > "%TEMP%\tvime.txt" 2>nul
set "IMEPKG="
for /f "tokens=1 delims=/" %%I in ('type "%TEMP%\tvime.txt"') do set "IMEPKG=%%I"
rem --- first run: back up app list and original settings
if not exist "%REP%\backup-packages.txt" (
  "%ADB%" -s %TV% shell pm list packages -f > "%REP%\backup-packages.txt" 2>&1
  "%ADB%" -s %TV% shell pm list packages -d > "%REP%\backup-disabled.txt" 2>&1
  type nul > "%REP%\baseline-settings.bat"
  "%ADB%" -s %TV% shell settings get global window_animation_scale > "%TEMP%\tvs.txt" 2>nul
  set "V=null"
  for /f "usebackq delims=" %%v in ("%TEMP%\tvs.txt") do set "V=%%v"
  >>"%REP%\baseline-settings.bat" echo set "ORIG_window_animation_scale=!V!"
  "%ADB%" -s %TV% shell settings get global transition_animation_scale > "%TEMP%\tvs.txt" 2>nul
  set "V=null"
  for /f "usebackq delims=" %%v in ("%TEMP%\tvs.txt") do set "V=%%v"
  >>"%REP%\baseline-settings.bat" echo set "ORIG_transition_animation_scale=!V!"
  "%ADB%" -s %TV% shell settings get global animator_duration_scale > "%TEMP%\tvs.txt" 2>nul
  set "V=null"
  for /f "usebackq delims=" %%v in ("%TEMP%\tvs.txt") do set "V=%%v"
  >>"%REP%\baseline-settings.bat" echo set "ORIG_animator_duration_scale=!V!"
  "%ADB%" -s %TV% shell settings get global wifi_scan_always_enabled > "%TEMP%\tvs.txt" 2>nul
  set "V=null"
  for /f "usebackq delims=" %%v in ("%TEMP%\tvs.txt") do set "V=%%v"
  >>"%REP%\baseline-settings.bat" echo set "ORIG_wifi_scan_always_enabled=!V!"
  echo  First run: the TV's app list and settings were backed up to the reports folder.
)
if not exist "%REP%\baseline-disabled.txt" (
  type nul > "%REP%\baseline-disabled.txt"
  for /f "tokens=1,* delims=:" %%A in ('type "%REP%\backup-disabled.txt"') do if "%%A"=="package" >>"%REP%\baseline-disabled.txt" echo %%B
)
:menu
echo.
echo  ======================================================
echo    1  Recommended clean-up      safe, one step
echo    2  Optional apps             confirm each one
echo    3  Restore selected apps     choose from a list
echo    4  Restore all changes       full undo
echo    5  Memory status
echo    Q  Quit
echo  ======================================================
choice /c 12345Q /n /m "  Select an option: "
if errorlevel 6 goto quit
if errorlevel 5 goto mem
if errorlevel 4 goto undo
if errorlevel 3 goto restoresel
if errorlevel 2 goto extras
if errorlevel 1 goto recommended
:recommended
echo.
echo  Disabling telemetry, promotional apps and recommendation feeds...
call :dis com.tcl.bi "TCL analytics and telemetry"
call :dis com.tcl.messagebox "TCL promotional notifications"
call :dis com.tcl.overseasappshow "TCL app showcase and promotions"
call :dis com.tcl.esticker "Retail demo sticker"
call :dis com.tcl.usercenter "TCL account centre"
call :dis com.tcl.notereminder "TCL reminder app"
call :dis android.autoinstalls.config.tcl.device "Play auto-install service, re-installs bloatware"
call :dis com.google.android.feedback "Google feedback reporter"
call :dis com.google.android.play.games "Google Play Games"
call :dis com.android.printspooler "Print service"
call :dis com.tcl.waterfall.overseas "TCL Channel content feed"
call :dis com.google.android.tvrecommendations "Home screen recommendation rows"
call :dis com.tcl.copydatatotv "Copy Data to TV"
call :dis com.google.android.marvin.talkback "TalkBack screen reader"
call :dis com.google.android.syncadapters.calendar "Google Calendar sync"
call :dis com.android.wallpaper.livepicker "Live wallpaper picker"
echo  Applying speed settings: animations 0.5x, background Wi-Fi scanning off, app caches cleared...
"%ADB%" -s %TV% shell settings put global window_animation_scale 0.5
"%ADB%" -s %TV% shell settings put global transition_animation_scale 0.5
"%ADB%" -s %TV% shell settings put global animator_duration_scale 0.5
"%ADB%" -s %TV% shell settings put global wifi_scan_always_enabled 0
"%ADB%" -s %TV% shell pm trim-caches 999G >nul 2>&1
>>"%LOG%" echo %date% %time% SETTINGS animations 0.5, wifi scan off
call :testlist
goto menu
:extras
echo.
echo  Answer Y only for apps you do not use.
call :ask com.tcl.tv.tclhome_master "TCL Home app - the TCL tiles"
call :ask com.tcl.tv.tclhome_passive "TCL Home background service"
call :ask com.google.android.youtube.tvmusic "YouTube Music"
call :ask com.amazon.amazonvideo.livingroom "Prime Video"
call :ask com.tcl.browser "TCL Browser"
call :ask com.tcl.miracast "Screen mirroring - Miracast"
call :ask com.tcl.MultiScreenInteraction_TV "T-Cast phone link"
call :ask com.google.android.katniss "Google voice search - the remote's mic button will stop working"
call :ask com.tcl.ui_mediaCenter "TCL Media Center - USB video player, use VLC instead"
call :ask com.google.android.apps.mediashell "Chromecast built-in - phone casting AND the Ambient screensaver will stop working"
call :testlist
goto menu
:undo
echo.
echo  Restoring all apps and the original settings...
call :en com.tcl.bi
call :en com.tcl.messagebox
call :en com.tcl.overseasappshow
call :en com.tcl.esticker
call :en com.tcl.usercenter
call :en com.tcl.notereminder
call :en android.autoinstalls.config.tcl.device
call :en com.google.android.feedback
call :en com.google.android.play.games
call :en com.android.printspooler
call :en com.tcl.waterfall.overseas
call :en com.google.android.tvrecommendations
call :en com.tcl.copydatatotv
call :en com.google.android.marvin.talkback
call :en com.google.android.syncadapters.calendar
call :en com.android.wallpaper.livepicker
call :en com.tcl.tv.tclhome_master
call :en com.tcl.tv.tclhome_passive
call :en com.google.android.youtube.tvmusic
call :en com.amazon.amazonvideo.livingroom
call :en com.tcl.browser
call :en com.tcl.miracast
call :en com.tcl.MultiScreenInteraction_TV
call :en com.google.android.katniss
call :en com.tcl.ui_mediaCenter
call :en com.google.android.apps.mediashell
call :getdisabled
for /l %%i in (1,1,%N%) do (
  findstr /x /l /c:"!PK%%i!" "%REP%\baseline-disabled.txt" >nul
  if errorlevel 1 (
    call :en !PK%%i!
    echo    [restored] !PK%%i!
  )
)
set "ORIG_window_animation_scale=1.0"
set "ORIG_transition_animation_scale=1.0"
set "ORIG_animator_duration_scale=1.0"
set "ORIG_wifi_scan_always_enabled=1"
if exist "%REP%\baseline-settings.bat" call "%REP%\baseline-settings.bat"
if /i "!ORIG_window_animation_scale!"=="null" ("%ADB%" -s %TV% shell settings delete global window_animation_scale >nul 2>&1) else ("%ADB%" -s %TV% shell settings put global window_animation_scale !ORIG_window_animation_scale!)
if /i "!ORIG_transition_animation_scale!"=="null" ("%ADB%" -s %TV% shell settings delete global transition_animation_scale >nul 2>&1) else ("%ADB%" -s %TV% shell settings put global transition_animation_scale !ORIG_transition_animation_scale!)
if /i "!ORIG_animator_duration_scale!"=="null" ("%ADB%" -s %TV% shell settings delete global animator_duration_scale >nul 2>&1) else ("%ADB%" -s %TV% shell settings put global animator_duration_scale !ORIG_animator_duration_scale!)
if /i "!ORIG_wifi_scan_always_enabled!"=="null" ("%ADB%" -s %TV% shell settings delete global wifi_scan_always_enabled >nul 2>&1) else ("%ADB%" -s %TV% shell settings put global wifi_scan_always_enabled !ORIG_wifi_scan_always_enabled!)
>>"%LOG%" echo %date% %time% RESTORE ALL
echo  All changes have been reversed. Restart the TV to finish.
goto menu
:restoresel
echo.
call :getdisabled
if %N%==0 (
  echo  There are no disabled apps on this TV.
  goto menu
)
echo  Currently disabled apps:
for /l %%i in (1,1,%N%) do echo    %%i  !PK%%i!
echo.
echo  Enter the numbers of the apps to restore, separated by spaces - for example: 1 4 7
set "SEL="
set /p "SEL=  Apps to restore, or press Enter to return to the menu: "
if not defined SEL goto menu
set "SEL=!SEL:,= !"
set "DID=0"
for %%n in (!SEL!) do (
  set "SELN=0"
  set /a SELN=%%n 2>nul
  if !SELN! GEQ 1 if !SELN! LEQ %N% (
    for %%k in (!SELN!) do call :en !PK%%k!
    for %%k in (!SELN!) do echo    [restored] !PK%%k!
    set "DID=1"
  )
  if !SELN! LSS 1 echo    [skipped]  %%n is not on the list
  if !SELN! GTR %N% echo    [skipped]  %%n is not on the list
)
if "!DID!"=="1" echo  Restart the TV for the restored apps to start normally.
goto restoresel
:getdisabled
set N=0
"%ADB%" -s %TV% shell pm list packages -d > "%TEMP%\tvdis.txt" 2>&1
for /f "tokens=1,* delims=:" %%A in ('type "%TEMP%\tvdis.txt"') do (
  if "%%A"=="package" (
    set /a N+=1
    set "PK!N!=%%B"
  )
)
exit /b 0
:mem
echo.
"%ADB%" -s %TV% shell cat /proc/meminfo > "%TEMP%\tvmem.txt" 2>nul
for /f "tokens=1,2" %%a in ('findstr /b "MemTotal MemAvailable" "%TEMP%\tvmem.txt"') do (
  set /a MB=%%b/1024
  echo    %%a !MB! MB
)
echo  For a fair comparison, check this a few minutes after restarting the TV.
goto menu
:quit
echo.
choice /c YN /m "  Turn off USB debugging on the TV now - recommended"
if errorlevel 2 goto quit2
"%ADB%" -s %TV% shell settings put global adb_enabled 0 >nul 2>&1
echo  USB debugging has been turned off. Turn it on again on the TV before the next run.
goto bye
:quit2
echo  Remember to turn off USB debugging on the TV: Settings - Developer options.
"%ADB%" disconnect %TV% >nul 2>&1
:bye
pause
exit /b 0
:testlist
echo.
echo  Done. Restart the TV, then check:
echo    Home button, Source/HDMI inputs, remote, sound, Wi-Fi, Netflix, YouTube, on-screen keyboard.
echo  If anything is wrong, run this tool again and use option 3 or 4 to restore apps.
exit /b 0
:dis
if /i "%1"=="%HOMEPKG%" (
  echo    [kept]     %~2 - it is this TV's home screen
  exit /b 0
)
if /i "%1"=="%IMEPKG%" (
  echo    [kept]     %~2 - it is this TV's keyboard
  exit /b 0
)
"%ADB%" -s %TV% shell pm disable-user --user 0 %1 > "%TEMP%\tvd.txt" 2>&1
findstr /i "disabled-user" "%TEMP%\tvd.txt" >nul
if errorlevel 1 (
  echo    [skipped]  %~2 - not installed on this TV
) else (
  echo    [disabled] %~2
  >>"%LOG%" echo %date% %time% DISABLED %1
)
exit /b 0
:ask
choice /c YN /m "   Disable %~2"
if errorlevel 2 exit /b 0
call :dis %1 "%~2"
exit /b 0
:en
"%ADB%" -s %TV% shell pm enable %1 >nul 2>&1
>>"%LOG%" echo %date% %time% ENABLED %1
exit /b 0
:noconn
echo.
echo  Could not connect to %TV%.
echo  Check that the TV is on, on the same network as this PC, USB debugging is ON, and the IP is correct.
choice /c YN /m "  Try a different IP address"
if errorlevel 2 goto fail
set "TV_IP="
goto askip
:getadb
set ADB=
for %%D in ("%HERE%platform-tools\" "%HERE%" "C:\platform-tools\" "%USERPROFILE%\Downloads\platform-tools\" "%USERPROFILE%\Desktop\platform-tools\") do (
  if not defined ADB if exist "%%~Dadb.exe" set "ADB=%%~Dadb.exe"
)
if not defined ADB for /f "delims=" %%A in ('where adb 2^>nul') do if not defined ADB set "ADB=%%A"
if defined ADB exit /b 0
echo  adb was not found. Downloading Google's official Android SDK Platform-Tools...
curl -L -s -o "%TEMP%\platform-tools.zip" https://dl.google.com/android/repository/platform-tools-latest-windows.zip
if exist "%TEMP%\platform-tools.zip" tar -xf "%TEMP%\platform-tools.zip" -C "%HERE%."
if exist "%HERE%platform-tools\adb.exe" set "ADB=%HERE%platform-tools\adb.exe"
if defined ADB exit /b 0
echo  Download failed. Download SDK Platform-Tools from developer.android.com/tools/releases/platform-tools,
echo  unzip it into this folder, and run this tool again.
exit /b 1
:fail
pause
exit /b 1
