# NotchIsland

Eine eigenständige, an "Dynamic Island" angelehnte Notch-Utility-App für macOS,
mit Fokus auf Musiksteuerung (Apple Music & Spotify).

- **Deployment Target:** macOS 11.0 (Big Sur) oder neuer
- **Notch-Optik:** aktiviert sich automatisch auf Geräten mit echtem Notch
  (z. B. MacBook Air M2/M3, MacBook Pro 14"/16"). Auf allen anderen Macs
  (inkl. echten Big-Sur-Geräten ohne Notch) läuft die App als schwebendes
  Pill-Fenster oben mittig im Bildschirm – Funktion ist identisch.
- **Kein hand-kompiliertes Binary:** Da hier keine Mac-Build-Umgebung zur
  Verfügung steht, sind das die vollständigen Swift/SwiftUI-Quelldateien.
  Du baust die App selbst in Xcode (kostenlos, ca. 5 Minuten Setup).

## Installation OHNE irgendetwas lokal zu installieren (Cloud-Build)

Falls du auch die Command Line Tools nicht installieren willst: Der Ordner
enthält bereits `.github/workflows/build.yml` — damit baut **GitHub**
die App für dich auf einem echten Mac-Server, komplett kostenlos.

1. Kostenlosen Account auf [github.com](https://github.com) anlegen (falls noch keiner vorhanden)
2. Neues **öffentliches** Repository erstellen (z. B. `notch-island`)
3. Diesen kompletten Ordnerinhalt hochladen — entweder per Drag & Drop
   auf der GitHub-Webseite ("Add file → Upload files") oder per Git:
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git branch -M main
   git remote add origin https://github.com/DEIN-NAME/notch-island.git
   git push -u origin main
   ```
4. Auf GitHub im Repo auf den Tab **Actions** gehen → Workflow
   "Build NotchIsland" sollte automatisch starten (dauert 1–2 Minuten)
5. Nach Abschluss: auf den fertigen Workflow-Lauf klicken → ganz unten
   bei **Artifacts** liegt `NotchIsland-dmg` zum Download bereit
6. DMG öffnen → App auf `Applications` ziehen, fertig

Kein Terminal, kein Xcode, keine Command Line Tools auf deinem Mac nötig —
nur ein Browser und ein GitHub-Account. Einziger Nachteil: Das Repo muss
öffentlich sein, damit der Mac-Runner kostenlos ist (bei einem privaten
Repo sind es begrenzte Gratis-Minuten pro Monat, reicht aber locker für
gelegentliches Bauen).

## Installation OHNE Xcode-IDE (lokal per Terminal)

Du brauchst dafür nur die kostenlosen **Command Line Tools** (ca. 500 MB,
kein App-Store-Download nötig, keine IDE):

```bash
# 1. Command Line Tools installieren (falls noch nicht vorhanden)
xcode-select --install

# 2. In den Projektordner wechseln (dahin, wo Package.swift liegt)
cd /pfad/zu/NotchIsland

# 3. Bauen (erzeugt NotchIsland.app UND NotchIsland.dmg)
./build.sh

# 4a. Per DMG installieren (wie eine normal heruntergeladene Mac-App)
open NotchIsland.dmg
# → im aufgehenden Fenster die App auf den "Applications"-Ordner ziehen

# 4b. Oder direkt ohne DMG
mv NotchIsland.app /Applications/
open /Applications/NotchIsland.app
```

Da die App **ad-hoc signiert** ist (kein zahlungspflichtiger Apple
Developer Account nötig), meldet macOS beim ersten Start eventuell
"nicht verifizierter Entwickler". Dann: **Rechtsklick auf die App →
Öffnen → nochmal Öffnen bestätigen** (nur beim allerersten Start nötig).

Danach fragt macOS nach Erlaubnis, Apple Music/Spotify per AppleScript
zu steuern — das ist normal, ohne diese Freigabe funktioniert die
Musikanzeige nicht (**Systemeinstellungen → Datenschutz & Sicherheit →
Automatisierung**, falls die Abfrage verpasst wurde).

Um die App bei jedem Login automatisch zu starten: **Systemeinstellungen
→ Allgemein → Anmeldeobjekte → +** → `NotchIsland.app` hinzufügen.

## Setup in Xcode (Alternative, falls du die IDE bevorzugst)

1. Xcode öffnen → **File → New → Project → macOS → App**
2. Product Name: `NotchIsland`, Interface: **SwiftUI**, Language: **Swift**
3. Projekt an einem beliebigen Ort speichern
4. Im Finder **alle `.swift`-Dateien sowie `Info.plist` und
   `NotchIsland.entitlements`** aus diesem Ordner in den Xcode-Projektnavigator
   ziehen (bestehende `ContentView.swift` und `App.swift`-Datei des
   Xcode-Templates vorher löschen bzw. durch diese Dateien ersetzen)
5. Projekteinstellungen → Target **NotchIsland** → **General**:
   - Minimum Deployments → **macOS 11.0**
6. Projekteinstellungen → Target **NotchIsland** → **Signing & Capabilities**:
   - **App Sandbox entfernen** (oder Custom Entitlements-Datei auf
     `NotchIsland.entitlements` setzen)
   - Signing Team auswählen (auch "Personal Team" reicht zum lokalen Testen)
7. **Cmd + R** → App bauen & starten

Beim ersten Start fragt macOS nach Berechtigung, Apple Music / Spotify
per AppleScript steuern zu dürfen — das ist normal und nötig, damit
Titel/Cover/Play-Pause funktionieren (**Systemeinstellungen → Datenschutz
& Sicherheit → Automatisierung**, falls die Abfrage verpasst wurde).

## Bedienung

- **Hovern** über die Insel → klappt auf, zeigt Cover, Titel, Fortschritt,
  Play/Pause/Skip
- **Maus weg** → klappt nach kurzer Verzögerung automatisch wieder ein
- **Klick** auf die Insel → Auf/Zu unabhängig vom Hover
- Menüleisten-Icon (Notensymbol) → Einstellungen / Beenden

## Dateien

| Datei | Zweck |
|---|---|
| `Package.swift` | Swift-Package-Manifest (macht Terminal-Build ohne Xcode möglich) |
| `build.sh` | Kompiliert, baut `.app`-Bundle, signiert ad-hoc |
| `Sources/NotchIsland/NotchIslandApp.swift` | App-Einstiegspunkt |
| `Sources/NotchIsland/AppDelegate.swift` | Menüleiste, Fenster-Setup, Lifecycle |
| `Sources/NotchIsland/NotchDetector.swift` | Erkennung ob echter Notch vorhanden ist (Big-Sur-Fallback inklusive) |
| `Sources/NotchIsland/NotchWindowController.swift` | Borderloses, transparentes Overlay-Fenster |
| `Sources/NotchIsland/NotchView.swift` | Die eigentliche Dynamic-Island-Optik (collapsed/expanded) |
| `Sources/NotchIsland/NotchViewModel.swift` | Zustand: expanded/collapsed, Auto-Collapse-Timer |
| `Sources/NotchIsland/NowPlayingController.swift` | AppleScript-Steuerung für Apple Music & Spotify |
| `Sources/NotchIsland/SettingsView.swift` | Einstellungsfenster |
| `Info.plist` | Bundle-Konfiguration, LSUIElement (keine Dock-Anzeige), Automation-Text |
| `NotchIsland.entitlements` | Erlaubt Apple-Events (AppleScript) ohne Sandbox-Blockade |

## Erweiterungsideen

- Datei-Dropzone als zweiter Tab in der erweiterten Ansicht
- System-Infos (Batterie, WLAN) als weiteres Panel
- Echtes Album-Cover über `Music.app`-Artwork-Export statt Platzhalter-Icon
