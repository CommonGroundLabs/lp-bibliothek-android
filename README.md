# LP · Bibliothek – Android-App

Installierbare Handy-App zur Seite [CommonGroundLabs/lp-bibliothek](https://github.com/CommonGroundLabs/lp-bibliothek):
dieselbe Oberfläche (Cover-Flow, Glas-Wand, Raster, Setlisten, Gig-Modus, Vorschauen …), aber
ohne Server und ohne Browser-Rahmen. Sammlung, Cover und – falls vorhanden – Vorschauen,
Trivia und Lücken-Analyse stecken im Paket und laufen komplett offline.

<img src="assets/icon-only.png" alt="App-Icon" width="160">

Die Web-Seite liegt als **Submodul** unter `lp-bibliothek/`. Deine Sammlungsdaten
(`web/collection.json`, `web/covers/`, `web/previews.json` …) bleiben dort lokal und sind
per `.gitignore` der Seite ausgeschlossen – sie landen in keinem Repo.

## Schnellstart

Voraussetzungen: **Android Studio** (bringt JDK und Android-SDK mit), **Node.js**, **Git**.

1. `git clone --recursive https://github.com/CommonGroundLabs/lp-bibliothek-android.git`
2. Sammlung holen – im Unterordner `lp-bibliothek/`: `python sync.py`, optional
   `sync_previews.py`, `sync_trivia.py`, `sync_gaps.py` (wie im README der Seite).
3. **`build_apk.cmd`** doppelklicken (holt fehlende Abhängigkeiten per `npm install` selbst)
   → `LP-Bibliothek.apk` liegt daneben.
4. Installieren: `adb install -r LP-Bibliothek.apk`, oder die Datei aufs Handy kopieren,
   dort öffnen und „Installation aus unbekannten Quellen“ erlauben.

Neue Sammlung = neuer Build: nach jedem Sync wieder `build_apk.cmd`. Die Seite im Submodul
auf den neuesten Stand bringen: `git submodule update --remote lp-bibliothek`.

## Was die App anders macht

- **Kein lokaler Server:** Discogs verbinden/Sync, Vorschauen, Trivia und Lücken nachladen
  sowie der Spotify-Export sind ausgeblendet (`IS_APP` in `app.js`). Diese Läufe passieren am
  Rechner und kommen mit dem nächsten Build mit; „Liste kopieren“ in der Setliste geht.
- **Zurück-Taste:** schließt erst Detail, Setliste, Menü, Statistik, Lücken, Gig-Modus …
  und legt die App sonst in den Hintergrund (statt sie zu beenden).
- **Randlos (edge-to-edge):** Kopfzeile, Panels, Setliste, Mini-Player, Dock und Gig-Modus
  halten Abstand zu Status- und Navigationsleiste (`env(safe-area-inset-*)`); Uhr/Akku in der
  Statusleiste folgen dem Hell/Dunkel-Modus der App (`SystemBars.setStyle`).
- **Links** (Discogs, YouTube, Wikipedia, Lücken-Cover) öffnen im Browser.
- **Schrift lokal:** Inter liegt in `web/fonts/`, das Aussehen ist offline identisch.

## Aufbau

```
lp-bibliothek-android/
├─ android/                 # Android-Projekt (Capacitor 9, Gradle)
├─ assets/                  # Icon-/Splash-Vorlagen für @capacitor/assets
├─ dev/make_icons.py        # Icon + Startbild zeichnen (Pillow)
├─ dev/build_when_ready.py  # baut neu, sobald Vorschauen/Trivia fertig sind
├─ build_apk.cmd            # npx cap sync + Gradle + APK ablegen
├─ capacitor.config.json    # App-ID, Name, webDir = lp-bibliothek/web, SystemBars
├─ package.json             # Capacitor 9, @capacitor/app, @capacitor/assets
├─ VERSION                  # Version der App (1.0 …), unabhaengig von der Seite
└─ lp-bibliothek/           # Submodul: Seite + lokale Sammlungsdaten
```

## Icons und Startbild neu erzeugen

```
python dev/make_icons.py
npx capacitor-assets generate --android --iconBackgroundColor "#0f0f13" --splashBackgroundColor "#0f0f13"
```

## Grenzen

- Debug-APK, nicht für den Play Store signiert; bei ~2700 Covern à 1100 px rund 210 MB.
- Die Daten stecken im Paket – Sammlungsänderungen brauchen einen neuen Build.
- Setlisten, BPM/Key und Tags liegen im App-Speicher (localStorage); für ein zweites Gerät
  die Setlisten-JSON exportieren und dort importieren.

## Lizenz

MIT – siehe [LICENSE der Seite](https://github.com/CommonGroundLabs/lp-bibliothek/blob/main/LICENSE).
