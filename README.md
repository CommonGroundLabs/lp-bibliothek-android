# LP · Bibliothek – Android-App

Installierbare Handy-App zur Seite [CommonGroundLabs/lp-bibliothek](https://github.com/CommonGroundLabs/lp-bibliothek):
dieselbe Oberfläche (Cover-Flow, Glas-Wand, Raster, Setlisten, Gig-Modus, Vorschauen …), aber
ohne Browser-Rahmen. Die App lädt die Sammlung **selbst von Discogs** (Benutzername + Personal
Access Token eintragen) und läuft danach **offline und ohne Rechner**. Wer die Sammlung schon
am Rechner hat, kann sie alternativ per QR-Code übernehmen – oder sie gleich in die APK
einbauen (`build_apk.cmd` ohne Zusatz).

<img src="assets/icon-only.png" alt="App-Icon" width="160">

## Installieren

Fertige APK: [Releases](https://github.com/CommonGroundLabs/lp-bibliothek-android/releases/latest)
→ `LP-Bibliothek-<Version>.apk` (aktuell 2.0.1, ~13 MB). Datei aufs Handy kopieren, öffnen und
„Installation aus unbekannten Quellen“ erlauben – oder per USB `adb install -r LP-Bibliothek-2.0.1.apk`.

### Erster Start: mit Discogs verbinden

1. **In der App** Discogs-Benutzername und **Personal Access Token** eintragen (Token auf
   [discogs.com/settings/developers](https://www.discogs.com/settings/developers) →
   „Generate new token“) und **Sammlung laden** antippen.
2. Die App holt Sammlung, Release-Details, Cover und dominante Farben direkt von der
   Discogs-API – mit denselben Regeln wie `sync.py`: ein Request pro Sekunde, für 2700 Alben
   rund eine Stunde. Der Fortschritt läuft mit, **Abbrechen** ist jederzeit möglich und beim
   nächsten Start geht es dort weiter (Bestand wird wiederverwendet). Der Token bleibt auf dem
   Gerät (lokaler App-Speicher), er geht nur an `api.discogs.com`.
3. Danach läuft die App offline. **☰ → Daten aktualisieren → Von Discogs aktualisieren** holt
   später nur Neues/Geändertes nach.

### Alternativ: Sammlung per QR-Code vom Rechner holen

1. Auf dem Rechner im Unterordner `lp-bibliothek/` **`start_lan.cmd`** starten (bzw.
   `python app_server.py --lan`), im Browser **☰ → Aufs Handy (QR)** öffnen – dort steht der
   QR-Code mit der Adresse (z. B. `http://192.168.178.30:8765/`). Android fragt beim ersten
   Holen nach „Geräte in der Nähe finden und anbinden“ (Android-17-Berechtigung
   `ACCESS_LOCAL_NETWORK`, ohne die kein Zugriff ins Heimnetz geht).
2. In der App im Start-Bildschirm **Vom Rechner holen (QR)** → **QR-Code scannen** (Kamera
   einmal erlauben) – oder die Adresse eintippen und **Sammlung laden**. Die App holt
   `collection.json`, alle Cover und – falls vorhanden – `previews.json`, `trivia.json`,
   `gaps.json` in den App-Speicher (`files/lpb`).
3. Jeder Webspace mit dem Ordner `web/` (HTTPS) geht als Quelle genauso. Später: **☰ → Daten
   aktualisieren** → Adresse/QR.

Beide Wege landen im selben App-Speicher und lassen sich kombinieren (z. B. erst per QR die
Sammlung + Vorschauen vom Rechner, danach neue Alben von Discogs). Die `/api`-Endpunkte des
Rechners (Discogs, Spotify) bleiben lokal erreichbar.

## Was die App anders macht

- **Kein lokaler Server:** Vorschauen, Trivia und Lücken nachladen sowie der Spotify-Export
  sind ausgeblendet; „Liste kopieren“ in der Setliste geht. Die Sammlung holt die App selbst –
  von Discogs (eigener Sync in `web/discogs.js`) oder per QR vom Rechner.
- **Zurück-Taste:** schließt erst Scanner, Detail, Setliste, Menü, Statistik, Lücken, Gig-Modus …
  und legt die App sonst in den Hintergrund (statt sie zu beenden).
- **Randlos (edge-to-edge):** Kopfzeile, Panels, Setliste, Mini-Player, Dock und Gig-Modus
  halten Abstand zu Status- und Navigationsleiste (`env(safe-area-inset-*)`); Uhr/Akku in der
  Statusleiste folgen dem Hell/Dunkel-Modus der App (`SystemBars.setStyle`).
- **Links** (Discogs, YouTube, Wikipedia, Lücken-Cover) öffnen im Browser.
- **Kopfzeile fürs Handy:** Die zweite Zeile füllt die Breite; Filter, Sortierung, Setliste
  und die drei Ansichts-Knöpfe (Cover-Flow / Raster / Glas) sind groß genug für den Daumen
  (44 px hoch, der Ansichts-Umschalter wächst mit der Displaybreite mit). Der Eintrag
  „Vollbild“ im ☰-Menü ist in der App ausgeblendet – dort gibt es ohnehin kein Fenster.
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
├─ VERSION                  # Version der App (2.0.1) – gleich wie Seite und Desktop-Programm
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
- Der Discogs-Sync in der App braucht Internet und etwa eine Stunde für 2700 Alben (ein Request
  pro Sekunde, Discogs-Limit); danach offline. Vorschauen, Trivia und Lücken entstehen weiter am
  Rechner (`sync_previews.py`, `sync_trivia.py`, `sync_gaps.py`) und kommen per QR-Update dazu.
- Setlisten, BPM/Key und Tags liegen im App-Speicher (localStorage); für ein zweites Gerät
  die Setlisten-JSON exportieren und dort importieren.

## Lizenz

MIT – siehe [LICENSE](LICENSE).
