# LP · Bibliothek – Android-App

Installierbare Handy-App zur Seite [CommonGroundLabs/lp-bibliothek](https://github.com/CommonGroundLabs/lp-bibliothek):
dieselbe Oberfläche (Cover-Flow, Glas-Wand, Raster, Setlisten, Gig-Modus, Vorschauen …), aber
ohne Browser-Rahmen. **Die APK bringt keine Sammlungsdaten mit** – die App holt Sammlung und
Cover beim ersten Start von deinem Rechner (oder einem beliebigen Webspace) und legt sie auf
dem Gerät ab. Danach läuft sie komplett offline.

<img src="assets/icon-only.png" alt="App-Icon" width="160">

## Installieren

Fertige APK: [Releases](https://github.com/CommonGroundLabs/lp-bibliothek-android/releases/latest)
→ `LP-Bibliothek-<Version>.apk` (aktuell 1.1). Datei aufs Handy kopieren, öffnen und „Installation
aus unbekannten Quellen“ erlauben – oder per USB `adb install -r LP-Bibliothek-1.1.apk`.

### Beim ersten Start: Sammlung holen

1. **Auf dem Rechner** die Sammlung wie gewohnt aktualisieren (`sync.py`, optional
   `sync_previews.py`, `sync_trivia.py`, `sync_gaps.py`) und den Server im Heimnetz freigeben:
   im Unterordner `lp-bibliothek/` **`start_lan.cmd`** doppelklicken (bzw.
   `python app_server.py --lan`). Im Fenster steht die Adresse, z. B.
   `http://192.168.178.30:8765/`. Die `/api`-Endpunkte (Discogs, Spotify) bleiben lokal
   erreichbar. Jeder Webspace mit dem Ordner `web/` funktioniert als Quelle genauso (HTTPS).
2. **In der App** die Adresse eintragen und **Sammlung laden** antippen. Android fragt beim
   ersten Mal nach „Geräte in der Nähe finden und anbinden“ – das ist die Android-17-Berechtigung
   `ACCESS_LOCAL_NETWORK`, ohne die kein Zugriff ins Heimnetz geht; einmal zustimmen genügt.
3. Die App holt `collection.json`, alle Cover und – falls auf dem Server vorhanden –
   `previews.json`, `trivia.json` und `gaps.json`. Der Fortschritt läuft mit; 2700 Cover
   brauchen im WLAN ein paar Minuten (im Emulator über localhost gemessen: ~2,5 min).

Später holt **☰ → Daten aktualisieren** Sammlung und Cover neu – nur was fehlt, die Adresse
ist gespeichert. Die Sammlung bleibt so aktuell, wie du sie am Rechner syncst.

## Was die App anders macht

- **Kein lokaler Server:** Discogs verbinden/Sync, Vorschauen, Trivia und Lücken nachladen
  sowie der Spotify-Export sind ausgeblendet; „Liste kopieren“ in der Setliste geht.
- **Zurück-Taste:** schließt erst Detail, Setliste, Menü, Statistik, Lücken, Gig-Modus …
  und legt die App sonst in den Hintergrund (statt sie zu beenden).
- **Randlos (edge-to-edge):** Kopfzeile, Panels, Setliste, Mini-Player, Dock und Gig-Modus
  halten Abstand zu Status- und Navigationsleiste (`env(safe-area-inset-*)`); Uhr/Akku in der
  Statusleiste folgen dem Hell/Dunkel-Modus der App (`SystemBars.setStyle`).
- **Links** (Discogs, YouTube, Wikipedia, Lücken-Cover) öffnen im Browser.
- **Schrift lokal:** Inter liegt in `web/fonts/`, das Aussehen ist offline identisch.

## Selbst bauen

Voraussetzungen: **Android Studio** (JDK + Android-SDK), **Node.js**, **Git**.

```
git clone --recursive https://github.com/CommonGroundLabs/lp-bibliothek-android.git
cd lp-bibliothek-android
npm install
build_apk.cmd        (Linux/macOS: npx cap sync android && android/gradlew assembleDebug)
```

`build_apk.cmd` sammelt die Web-Dateien aus `lp-bibliothek/web` (ohne Sammlungsdaten), ruft
`npx cap sync android` und Gradle auf und legt `LP-Bibliothek.apk` daneben. Die
Capacitor-Plugins verlangen eine Java-21-Toolchain; `android/settings.gradle` holt sie per
foojay-Resolver automatisch nach `~/.gradle/jdks`, auch wenn Android Studio nur sein eigenes
JDK mitbringt.

Die Seite im Submodul auf den neuesten Stand bringen: `git submodule update --remote lp-bibliothek`.

## Aufbau

```
lp-bibliothek-android/
├─ android/                 # Android-Projekt (Capacitor 9, Gradle)
│  └─ app/src/main/java/…/LocalNetPlugin.java   # ACCESS_LOCAL_NETWORK abfragen (Android 17)
├─ assets/                  # Icon-/Splash-Vorlagen für @capacitor/assets
├─ dev/make_icons.py        # Icon + Startbild zeichnen (Pillow)
├─ build_apk.cmd            # Web-Dateien sammeln + npx cap sync + Gradle + APK ablegen
├─ capacitor.config.json    # App-ID, Name, webDir = web (Staging), SystemBars
├─ package.json             # Capacitor 9, @capacitor/app, @capacitor/filesystem, @capacitor/assets
├─ VERSION                  # Version der App (1.1 …), unabhaengig von der Seite
├─ web/                     # Staging: wird beim Bauen aus lp-bibliothek/web gefuellt (gitignoriert)
└─ lp-bibliothek/           # Submodul: Seite + lokale Sammlungsdaten
```

Die App spricht den Server nur nativ an (`@capacitor/filesystem` `downloadFile`, JSON über
`convertFileSrc` aus dem App-Speicher `files/lpb`). Die Seite im WebView bleibt unter
`https://localhost`; `android:usesCleartextTraffic` erlaubt den HTTP-Aufruf ins Heimnetz.

## Icons und Startbild neu erzeugen

```
python dev/make_icons.py
npx capacitor-assets generate --android --iconBackgroundColor "#0f0f13" --splashBackgroundColor "#0f0f13"
```

## Grenzen

- Debug-APK (nicht für den Play Store signiert), 13 MB ohne Daten; mit Sammlung auf dem Gerät
  belegt die App ~200 MB Speicher.
- Das erste Laden braucht eine Verbindung zum Server (Heimnetz oder Webspace); danach offline.
- Setlisten, BPM/Key und Tags liegen im App-Speicher (localStorage); für ein zweites Gerät
  die Setlisten-JSON exportieren und dort importieren.

## Lizenz

MIT – siehe [LICENSE](LICENSE).
