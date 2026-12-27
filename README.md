# LP · Bibliothek – Android-App

Installierbare Handy-App zur Seite [CommonGroundLabs/lp-bibliothek](https://github.com/CommonGroundLabs/lp-bibliothek):
dieselbe Oberfläche (Cover-Flow, Glas-Wand, Raster, Setlisten, Gig-Modus, Vorschauen …), aber
ohne Browser-Rahmen. Die App läuft **offline und ohne Rechner** – die Sammlung steckt entweder
in der APK (eigener Build, ~215 MB) oder wird einmalig per QR-Code vom Rechner geholt
(Release-APK, 13 MB).

<img src="assets/icon-only.png" alt="App-Icon" width="160">

## Installieren

Fertige APK: [Releases](https://github.com/CommonGroundLabs/lp-bibliothek-android/releases/latest)
→ `LP-Bibliothek-<Version>.apk` (aktuell 1.2). Datei aufs Handy kopieren, öffnen und „Installation
aus unbekannten Quellen“ erlauben – oder per USB `adb install -r LP-Bibliothek-1.2.apk`.

Diese Release-APK enthält keine Sammlung. Wer sie sofort eigenständig haben will (Sammlung,
Cover, Vorschauen, Trivia, Lücken eingebaut, kein Rechner nötig), baut sie einmal selbst:
`build_apk.cmd` ohne Zusatz (siehe „Selbst bauen“).

### Erster Start ohne eingebaute Daten: per QR-Code holen

1. **Auf dem Rechner** die Sammlung wie gewohnt aktualisieren (`sync.py`, optional
   `sync_previews.py`, `sync_trivia.py`, `sync_gaps.py`) und den Server im Heimnetz freigeben:
   im Unterordner `lp-bibliothek/` **`start_lan.cmd`** doppelklicken (bzw.
   `python app_server.py --lan`).
2. Im Browser auf dem Rechner **☰ → Aufs Handy (QR)** öffnen – dort steht der QR-Code mit der
   Adresse (z. B. `http://192.168.178.30:8765/`).
3. **In der App** **QR-Code scannen** antippen (Kamera einmal erlauben) und den Code anvisieren –
   oder die Adresse eintippen und **Sammlung laden**. Beim ersten Holen fragt Android zusätzlich
   nach „Geräte in der Nähe finden und anbinden“ – das ist die Android-17-Berechtigung
   `ACCESS_LOCAL_NETWORK`, ohne die kein Zugriff ins Heimnetz geht.
4. Die App holt `collection.json`, alle Cover und – falls vorhanden – `previews.json`,
   `trivia.json`, `gaps.json` in den App-Speicher (`files/lpb`). 2700 Cover brauchen im WLAN
   ein paar Minuten; danach ist sie offline.

Jeder Webspace mit dem Ordner `web/` (HTTPS) geht als Quelle genauso. Später holt
**☰ → Daten aktualisieren** Sammlung und Cover neu – nur was fehlt, die Adresse bleibt gespeichert.
Die `/api`-Endpunkte des Servers (Discogs, Spotify) bleiben lokal erreichbar.

## Was die App anders macht

- **Kein lokaler Server:** Discogs verbinden/Sync, Vorschauen, Trivia und Lücken nachladen
  sowie der Spotify-Export sind ausgeblendet; „Liste kopieren“ in der Setliste geht.
- **Zurück-Taste:** schließt erst Scanner, Detail, Setliste, Menü, Statistik, Lücken, Gig-Modus …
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
build_apk.cmd            (Linux/macOS: npx cap sync android && android/gradlew assembleDebug)
```

`build_apk.cmd` legt `web/` als Staging aus `lp-bibliothek/web` an, ruft `npx cap sync android`
und Gradle auf und kopiert die APK als `LP-Bibliothek.apk` nach oben. Zwei Varianten:

| Aufruf | Ergebnis |
|---|---|
| `build_apk.cmd` | APK **mit** Sammlung, Covern, Vorschauen, Trivia, Lücken (~215 MB) – läuft ohne Rechner |
| `build_apk.cmd nodata` | APK **ohne** Daten (~13 MB), wie das Release – holt per QR-Code/Adresse |

Beide Varianten teilen sich die App; eine per QR-Code geholte Sammlung liegt im App-Speicher
(`files/lpb`) und hat Vorrang vor den eingebauten Daten. Die Capacitor-Plugins verlangen eine
Java-21-Toolchain; `android/settings.gradle` holt sie per foojay-Resolver automatisch nach
`~/.gradle/jdks`, auch wenn Android Studio nur sein eigenes JDK mitbringt.

Die Seite im Submodul auf den neuesten Stand bringen: `git submodule update --remote lp-bibliothek`.

## Aufbau

```
lp-bibliothek-android/
├─ android/                 # Android-Projekt (Capacitor 9, Gradle)
│  └─ app/src/main/java/…/LocalNetPlugin.java   # ACCESS_LOCAL_NETWORK abfragen (Android 17)
├─ assets/                  # Icon-/Splash-Vorlagen für @capacitor/assets
├─ dev/make_icons.py        # Icon + Startbild zeichnen (Pillow)
├─ build_apk.cmd            # Staging + npx cap sync + Gradle + APK ablegen (optional "nodata")
├─ capacitor.config.json    # App-ID, Name, webDir = web (Staging), SystemBars
├─ package.json             # Capacitor 9, @capacitor/app, @capacitor/filesystem, @capacitor/assets
├─ VERSION                  # Version der App (1.2 …), unabhaengig von der Seite
├─ web/                     # Staging: wird beim Bauen aus lp-bibliothek/web gefuellt (gitignoriert)
└─ lp-bibliothek/           # Submodul: Seite + lokale Sammlungsdaten
```

Die App spricht den Server nur nativ an (`@capacitor/filesystem` `downloadFile`, JSON über
`convertFileSrc` aus dem App-Speicher `files/lpb`). Die Seite im WebView bleibt unter
`https://localhost`; `android:usesCleartextTraffic` erlaubt den HTTP-Aufruf ins Heimnetz.
Der QR-Scanner nutzt die WebView selbst (`getUserMedia` + `BarcodeDetector`) – Capacitor fragt
beim ersten Öffnen die Kamera-Berechtigung ab.

## Icons und Startbild neu erzeugen

```
python dev/make_icons.py
npx capacitor-assets generate --android --iconBackgroundColor "#0f0f13" --splashBackgroundColor "#0f0f13"
```

## Grenzen

- Debug-APK (nicht für den Play Store signiert). Mit eingebauter Sammlung ~215 MB, mit geholter
  Sammlung belegt die App ~200 MB im App-Speicher.
- Die Release-APK braucht beim ersten Laden eine Verbindung zum Server (Heimnetz oder Webspace);
  danach offline. Die eigengebaute Variante braucht gar nichts.
- Setlisten, BPM/Key und Tags liegen im App-Speicher (localStorage); für ein zweites Gerät
  die Setlisten-JSON exportieren und dort importieren.

## Lizenz

MIT – siehe [LICENSE](LICENSE).
