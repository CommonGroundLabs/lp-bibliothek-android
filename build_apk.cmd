@echo off
rem Baut die Android-App (Debug-APK) aus der Web-Seite im Unterordner lp-bibliothek
rem und legt sie als LP-Bibliothek.apk neben dieses Skript.
rem
rem   build_apk.cmd            -> APK MIT Sammlung (laeuft sofort eigenstaendig, ~215 MB)
rem   build_apk.cmd nodata     -> APK OHNE Daten (~13 MB); holt Sammlung und Cover per
rem                               QR-Code/Adresse vom Server (lp-bibliothek: start_lan.cmd)
rem
rem Voraussetzung: Android Studio (JDK + Android-SDK), Node.js, Git.
setlocal enabledelayedexpansion
cd /d "%~dp0"

set "NODATA=0"
if /i "%~1"=="nodata" set "NODATA=1"
if /i "%~1"=="--nodata" set "NODATA=1"

if not exist "lp-bibliothek\web\index.html" (
  echo Web-Seite fehlt - Submodul wird geholt ...
  git submodule update --init --recursive || exit /b 1
)

if not exist "node_modules\@capacitor\cli" (
  echo Abhaengigkeiten fehlen - npm install laeuft ...
  call npm install || exit /b 1
)

set "JAVA_HOME="
for %%P in ("%ProgramFiles%\Android\Android Studio\jbr" "%ProgramFiles%\Android\Android Studio1\jbr" "%ProgramFiles%\Android\Android Studio2\jbr" "%LOCALAPPDATA%\Programs\Android Studio\jbr" "%ProgramFiles%\Android\Android Studio\jre") do (
  if exist "%%~P\bin\java.exe" set "JAVA_HOME=%%~P"
)
if not defined JAVA_HOME (
  echo Kein JDK aus Android Studio gefunden. Bitte Android Studio installieren oder JAVA_HOME auf ein JDK 21+ setzen.
  exit /b 1
)
echo JDK: !JAVA_HOME!

if not defined ANDROID_HOME (
  if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ANDROID_HOME=%LOCALAPPDATA%\Android\Sdk"
)
if not defined ANDROID_HOME (
  echo Android-SDK nicht gefunden. Bitte in Android Studio einmal den SDK Manager oeffnen oder ANDROID_HOME setzen.
  exit /b 1
)
if not exist "android\local.properties" (
  set "SDKPATH=!ANDROID_HOME:\=/!"
  > android\local.properties echo sdk.dir=!SDKPATH!
  echo SDK: !ANDROID_HOME!
)

if "!NODATA!"=="0" if not exist "lp-bibliothek\web\collection.json" (
  echo Hinweis: lp-bibliothek\web\collection.json fehlt - es entsteht eine APK ohne Sammlung.
  echo          Fuer eine eigenstaendige App vorher im Ordner lp-bibliothek "python sync.py" ausfuehren.
)

echo.
if "!NODATA!"=="1" (
  echo [1/4] Web-Dateien sammeln - ohne Sammlungsdaten ...
  if exist "web" rmdir /s /q "web"
  robocopy "lp-bibliothek\web" "web" /E /NFL /NDL /NJH /NJS /NP /XD covers /XF collection.json previews.json trivia.json gaps.json gaps_cache.json trivia_cache.json >nul
) else (
  echo [1/4] Web-Dateien sammeln - mit Sammlung und Covern ...
  if exist "web" rmdir /s /q "web"
  robocopy "lp-bibliothek\web" "web" /E /NFL /NDL /NJH /NJS /NP /XF gaps_cache.json trivia_cache.json collection.json.tmp >nul
)
if errorlevel 8 (
  echo Kopieren der Web-Dateien fehlgeschlagen.
  exit /b 1
)

echo [2/4] Web-Dateien in das Android-Projekt kopieren ...
call npx cap sync android || exit /b 1

echo [3/4] APK bauen (Gradle) ...
cd android
call .\gradlew.bat assembleDebug || exit /b 1
cd ..

echo [4/4] APK ablegen ...
copy /Y "android\app\build\outputs\apk\debug\app-debug.apk" "LP-Bibliothek.apk" >nul || exit /b 1
for %%F in ("LP-Bibliothek.apk") do echo Fertig: %%~fF (%%~zF Bytes)
if "!NODATA!"=="1" echo Diese APK enthaelt keine Daten: beim ersten Start QR-Code am Rechner scannen oder Adresse eintragen.
if "!NODATA!"=="0" echo Die Sammlung ist eingebaut - die App laeuft ohne Rechner; Neues holt sie spaeter per QR-Code/Adresse.
echo Installieren per USB-Kabel:  adb install -r LP-Bibliothek.apk
echo Oder die Datei aufs Handy kopieren und dort oeffnen (Installation aus unbekannten Quellen erlauben).
endlocal
