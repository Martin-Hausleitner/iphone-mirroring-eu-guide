# iPhone Mirroring in der EU + AI-Steuerung via OpenAI Codex

Eine vollständige Anleitung in zwei Teilen:

1. **Teil 1:** iPhone-Synchronisierung (iPhone Mirroring) in der EU auf macOS aktivieren
2. **Teil 2:** Das gespiegelte iPhone per OpenAI Codex CLI (Computer Use auf macOS) steuern

Stand: Mai 2026 · macOS 26.x (Tahoe / Crystal) · iOS 18+ / iOS 26+

---

## ⚠️ Status macOS 26.3 — Bypass teilweise eingeschränkt (verifiziert 2026-05-10)

Apple hat zwischen macOS 26.1 und 26.3 eine **prozess-basierte Sandbox/MAC-Policy** eingeführt:

- `/private/var/db/os_eligibility/eligibility.plist` darf nur noch von `/usr/libexec/eligibilityd` geschrieben werden
- Andere Root-Prozesse bekommen **`Operation not permitted` (EPERM)** — auch wenn SIP-Status normal "enabled" zeigt und keine `chflags`/`xattr` gesetzt sind
- **Das bedeutet: der LaunchDaemon-Loop (Schritt 6) funktioniert auf macOS 26.3 NICHT mehr.** Daemon läuft, schreibt aber nichts (Log voller EPERM-Errors)

**Was noch funktioniert:** Eine **interaktive `sudo`-Session aus dem Terminal** hat anscheinend noch genug Sandbox-Kontext, um zu schreiben. iPhone Mirroring cached den Eligibility-Check beim App-Start. Workaround:

1. Terminal öffnen
2. `sudo python3 .../enable.py` ausführen (siehe Schritt 4)
3. **Direkt** danach iPhone-Mirroring-App öffnen (`open -a "iPhone Mirroring"`)
4. **Sofort** auf *Verbinden* klicken — innerhalb weniger Sekunden, bevor `eligibilityd` zurücksetzt

Praktisches Wrapper-Skript dafür: [`scripts/quick-enable.sh`](#quick-enable-wrapper-für-macos-263).

Auf **macOS 26.1 oder älter / Sequoia 15.x** funktioniert die komplette Anleitung inkl. Loop-Daemon noch normal.

Updates dazu: [Pauli1Go/iphone-mirroring-eu-enabler/issues](https://github.com/Pauli1Go/iphone-mirroring-eu-enabler/issues).

---

## Disclaimer

- Verstößt gegen Apples Nutzungsbedingungen. Kein bekanntes Bann-Risiko, aber theoretisch möglich.
- Bricht regelmäßig nach macOS-Updates – musst du dann ggf. neu anwenden.
- Nutzung auf eigenes Risiko. Diese Anleitung ist rein informativ.
- Apple bietet die iPhone-Synchronisierung in der EU nicht an, weil sie laut Apple den Digital Markets Act (DMA) nicht sicher umsetzen können (Stand Juni 2025, bestätigt Mai 2026).

---

# Teil 1 – iPhone Mirroring in der EU aktivieren

## Voraussetzungen

| Komponente | Anforderung |
|---|---|
| Mac | macOS Sequoia 15+ (getestet bis 26.3) |
| iPhone | iOS 18+ |
| Apple ID | iCloud-Account egal welches Land · App-Store-Account auf iPhone muss US sein |
| Beide Geräte | Selber iCloud-Account, Bluetooth+WLAN aktiv, gleiches WLAN |

## Schritt 1 – US-Apple-ID erstellen (falls keine vorhanden)

1. Browser öffnen → [appleid.apple.com](https://appleid.apple.com)
2. *Apple-Account erstellen* klicken
3. Land/Region: **United States** wählen
4. Daten ausfüllen mit einer **gültigen US-Adresse** (Apple verifiziert nicht streng, aber Adresse muss real existieren, z. B. eine US-Hoteladresse)
5. E-Mail-Verifizierung abschließen
6. Beim ersten App-Store-Login später → Zahlungsmethode **"None"** wählen (nur möglich vor erstem Kauf)

## Schritt 2 – iPhone auf US-Apple-ID umstellen

> Achtung: Nur den App-Store-Login wechseln, **nicht den iCloud-Account**.

1. *Einstellungen* → ganz oben dein Name → *Medien & Käufe* → *Abmelden*
2. Wieder auf *Medien & Käufe* tippen → *Anmelden*
3. Mit der **US-Apple-ID** anmelden
4. Dialog "An iCloud anmelden?" → **Nein/Abbrechen** (sonst überschreibt es deinen iCloud-Account!)
5. AGB akzeptieren

**Verifizierung:** App Store öffnen → unten rechts auf dein Profilbild → Country/Region sollte "United States" zeigen.

## Schritt 3 – Mac: Full Disk Access für Terminal aktivieren

1. *Systemeinstellungen* → *Datenschutz & Sicherheit* → *Festplattenvollzugriff*
2. **+** klicken → *Programme* → *Dienstprogramme* → **Terminal** → *Öffnen*
3. Schalter aktivieren
4. Terminal komplett beenden (`Cmd+Q`) und neu öffnen

## Schritt 4 – Bypass-Skript ausführen

Das Skript modifiziert `/private/var/db/os_eligibility/eligibility.plist` und setzt:

- `OS_ELIGIBILITY_DOMAIN_IRON.os_eligibility_answer_t` → `4`
- `OS_ELIGIBILITY_INPUT_COUNTRY_BILLING` → `3`
- `OS_ELIGIBILITY_INPUT_COUNTRY_LOCATION` → `3`

```bash
git clone https://github.com/Pauli1Go/iphone-mirroring-eu-enabler.git
cd iphone-mirroring-eu-enabler
sudo python3 enable.py
```

Erwartete Ausgabe: `Plist file updated successfully!` – die iPhone-Synchronisierung-App öffnet sich automatisch.

## Schritt 5 – iPhone und Mac koppeln

Nach erfolgreichem Patch **direkt** verbinden (auf macOS 26 setzt das System Werte nach Sekunden zurück):

1. iPhone-Synchronisierung-App ist offen → *Fortfahren*
2. iPhone-Bestätigungsdialog → *Erlauben*
3. Mitteilungen erlauben (optional)
4. Auth-Modus wählen (jedes Mal vs. automatisch)

## Quick-Enable Wrapper (für macOS 26.3 — wenn Loop-Daemon broken ist)

Wenn der Loop-Daemon mit `Operation not permitted` (EPERM) errored, brauchst du den interaktiven Sudo-Workflow:

```bash
#!/usr/bin/env bash
# scripts/quick-enable.sh — eine Zeile, immer wieder ausführbar vor jedem Verbindungsversuch
set -e
ENABLE_PY="$(dirname "$0")/../iphone-mirroring-eu-enabler/enable.py"
sudo /usr/bin/python3 "$ENABLE_PY"
open -a "iPhone Mirroring"
```

Speichern als `scripts/quick-enable.sh`, ausführbar machen, dann vor jedem Verbindungsversuch:

```bash
chmod +x scripts/quick-enable.sh
./scripts/quick-enable.sh
# → Mac-Passwort eingeben (oder Touch-ID via sudo, siehe `mo touchid enable`)
# → iPhone Mirroring öffnet sich
# → SOFORT auf "Verbinden" klicken (Window von wenigen Sekunden!)
```

Sobald die App den iPhone-Bildschirm zeigt, läuft sie für die Session durch — der Eligibility-Check wird nur beim Connect gemacht, nicht permanent.

**Optional Touch-ID für sudo aktivieren** (damit's wirklich one-tap wird):
```bash
sudo sed -i.bak '1i\
auth       sufficient     pam_tid.so
' /etc/pam.d/sudo
```

## Schritt 6 – Loop-Daemon für dauerhafte Funktion (NUR auf macOS 26.1 / 15.x)

> **⚠️ Auf macOS 26.3 NICHT mehr funktional** wegen der prozess-basierten Sandbox-Policy (siehe Status-Sektion oben). Daemon läuft, Log spammt EPERM-Errors. Skip diesen Schritt und nutz stattdessen den Quick-Enable-Wrapper oben.

Auf macOS 26 (≤ 26.1) setzt das System die Eligibility-Werte nach kurzer Zeit zurück. Dafür gibt's den Loop-Daemon, der die Plist alle 3 Sekunden neu patcht.

```bash
git clone https://github.com/Pauli1Go/iphone-mirroring-eu-enabler-loop.git
cd iphone-mirroring-eu-enabler-loop
```

**Vor der Installation:** Code lesen!

```bash
cat update_plist.py
cat plistchecker.plist
```

Installation des LaunchDaemons (Pfade ggf. anpassen):

```bash
# Skript an festen Ort kopieren (NICHT /tmp – wird beim Reboot geleert)
sudo mkdir -p /usr/local/bin
sudo cp update_plist.py /usr/local/bin/iphone-mirroring-eu-update-plist.py

# LaunchDaemon-Plist anpassen, sodass sie auf den festen Pfad zeigt
sudo cp plistchecker.plist /Library/LaunchDaemons/com.iphone-mirroring-eu.plistchecker.plist

# Berechtigungen setzen
sudo chown root:wheel /Library/LaunchDaemons/com.iphone-mirroring-eu.plistchecker.plist
sudo chmod 644 /Library/LaunchDaemons/com.iphone-mirroring-eu.plistchecker.plist

# Daemon laden
sudo launchctl bootstrap system /Library/LaunchDaemons/com.iphone-mirroring-eu.plistchecker.plist
```

**Deinstallation:**
```bash
sudo launchctl bootout system/com.iphone-mirroring-eu.plistchecker
sudo rm /Library/LaunchDaemons/com.iphone-mirroring-eu.plistchecker.plist
sudo rm /usr/local/bin/iphone-mirroring-eu-update-plist.py
```

## Troubleshooting Teil 1

| Problem | Lösung |
|---|---|
| "iPhone Mirroring not available in your country" | iPhone-App-Store-ID prüfen (muss US sein), Skript nochmal laufen lassen, **direkt** danach verbinden |
| "Permission denied" beim Skript | Full Disk Access für Terminal nicht aktiv → Schritt 3 |
| Skript läuft, aber Werte werden zurückgesetzt | macOS 26.1 / 15.x: Loop-Daemon → Schritt 6 · macOS 26.2+: Quick-Enable Wrapper |
| Verbindung bricht nach 1–2 Min ab | Loop-Daemon nötig (auf 26.1) — auf 26.3 nicht möglich, neu Quick-Enable + reconnect |
| Daemon-Log spammt `Operation not permitted` | macOS 26.2+: bypass via Daemon ist tot, Quick-Enable Wrapper nutzen |
| iPhone meldet "iCloud erforderlich" | iCloud-Account am iPhone (oben in Einstellungen) muss derselbe sein wie am Mac |
| App Store am iPhone zeigt EU-Apps | Abmeldung war nicht vollständig → Schritt 2 wiederholen |

---

# Teil 2 – iPhone via OpenAI Codex CLI steuern

## Was geht und was nicht – ehrliche Einschätzung

OpenAI Codex CLI hat **kein natives GUI-Computer-Use** (anders als Anthropic Claude Computer Use API). Aber Codex hat:

- Vollen Shell-Zugriff
- Kann beliebige Skripte ausführen
- Kann **AppleScript** via `osascript` aufrufen

→ Damit lässt sich die iPhone-Mirroring-App auf dem Mac steuern (Klicks, Keystrokes, Fenster-Operationen). Das ist nicht so elegant wie ein nativer Computer-Use-Agent, funktioniert aber.

**Realistische Einschränkungen:**
- AppleScript "sieht" das gespiegelte iPhone-Display nicht inhaltlich (kein OCR/Vision out of the box)
- Codex muss Klick-Koordinaten kennen oder erraten
- Für echte Vision-basierte Steuerung: kombiniere Codex mit Screenshot + Vision-Modell (siehe unten)

## Schritt 1 – OpenAI Codex CLI installieren

Voraussetzung: Node.js 20+ oder Homebrew.

```bash
# Über npm
npm install -g @openai/codex

# Oder via Homebrew
brew install codex
```

API-Key setzen (von [platform.openai.com](https://platform.openai.com/api-keys)):

```bash
export OPENAI_API_KEY="sk-..."
# Permanent in ~/.zshrc:
echo 'export OPENAI_API_KEY="sk-..."' >> ~/.zshrc
```

Test:
```bash
codex "Say hello"
```

## Schritt 2 – Codex Computer-Use auf macOS einrichten

Codex CLI arbeitet von Haus aus im aktuellen Arbeitsverzeichnis und kann Shell-Kommandos ausführen. Für GUI-Steuerung musst du ihm AppleScript-Werkzeuge an die Hand geben.

Erstelle in deinem Projektordner eine `AGENTS.md` (Codex liest die als Projekt-Kontext):

```markdown
# Codex Computer-Use Tools für macOS

Du kannst den Mac über Shell + AppleScript steuern. Verfügbare Werkzeuge:

## Apps öffnen / fokussieren
\`\`\`bash
osascript -e 'tell application "iPhone Mirroring" to activate'
\`\`\`

## Klick simulieren (cliclick installieren: brew install cliclick)
\`\`\`bash
cliclick c:500,400         # Klick bei x=500, y=400
cliclick t:"Hello World"   # Text tippen
cliclick kp:return         # Enter drücken
\`\`\`

## Screenshot des aktiven Fensters
\`\`\`bash
screencapture -l$(osascript -e 'tell app "iPhone Mirroring" to id of window 1') /tmp/iphone-screen.png
\`\`\`

## iPhone-Mirroring-Fenster-Position abfragen
\`\`\`applescript
tell application "System Events"
  tell process "iPhone Mirroring"
    get position of window 1
    get size of window 1
  end tell
end tell
\`\`\`
```

## Schritt 3 – cliclick installieren (für Mausklicks)

```bash
brew install cliclick
```

`cliclick` simuliert Mausklicks und Tastatureingaben aus der Shell – essenziell für das gespiegelte iPhone.

> Berechtigungen: *Systemeinstellungen → Datenschutz & Sicherheit → Bedienungshilfen* → Terminal **und** Codex (falls als App) erlauben.

## Schritt 4 – iPhone-Mirroring-Steuerung mit Codex

Beispiel-Prompt:

```bash
codex "Öffne die iPhone-Mirroring-App, mach einen Screenshot des Fensters,
analysiere wo die WhatsApp-App auf dem Homescreen ist und tippe sie an.
Nutze cliclick für die Klicks. Das iPhone-Mirroring-Fenster ist der einzige
Bereich auf dem Bildschirm, der das iPhone zeigt."
```

Codex wird dann (typischerweise):
1. `osascript` ausführen, um die App zu fokussieren
2. `screencapture` aufrufen
3. Bild-Analyse machen (wenn Modell mit Vision aktiv: `gpt-4o`, `o3` etc.)
4. `cliclick` mit den errechneten Koordinaten

## Schritt 5 – Vision-Loop für autonome Steuerung

Für echte autonome Steuerung schreib einen Loop-Skript, das Codex/GPT-4o als Eyes nutzt:

```python
# iphone_agent.py
import subprocess
import base64
import openai
import time

client = openai.OpenAI()

def screenshot_iphone():
    subprocess.run(["screencapture", "-x", "-l",
                    get_window_id(), "/tmp/iphone.png"])
    with open("/tmp/iphone.png", "rb") as f:
        return base64.b64encode(f.read()).decode()

def get_window_id():
    result = subprocess.run([
        "osascript", "-e",
        'tell app "iPhone Mirroring" to id of window 1'
    ], capture_output=True, text=True)
    return result.stdout.strip()

def execute_action(action):
    # action format: {"type": "click", "x": 100, "y": 200}
    if action["type"] == "click":
        subprocess.run(["cliclick", f"c:{action['x']},{action['y']}"])
    elif action["type"] == "type":
        subprocess.run(["cliclick", f"t:{action['text']}"])
    elif action["type"] == "key":
        subprocess.run(["cliclick", f"kp:{action['key']}"])

def step(goal):
    img = screenshot_iphone()
    response = client.chat.completions.create(
        model="gpt-4o",
        messages=[{
            "role": "user",
            "content": [
                {"type": "text", "text": f"Ziel: {goal}. Was ist der nächste Klick? "
                                          "Antworte als JSON: "
                                          '{"type": "click|type|key", "x":..., "y":..., "text":..., "key":...}'},
                {"type": "image_url",
                 "image_url": {"url": f"data:image/png;base64,{img}"}}
            ]
        }]
    )
    # Parse response, execute, loop until done
    # ...

if __name__ == "__main__":
    goal = "Öffne WhatsApp und schreibe Mama 'Bin gleich da'"
    while not done():
        step(goal)
        time.sleep(2)
```

## Schritt 6 – iPhone-Mirroring-Tastaturkürzel

Beim aktivem iPhone-Mirroring-Fenster kann Codex direkt Tastatur-Shortcuts senden, ohne Klicks errechnen zu müssen:

| Aktion | Shortcut | cliclick-Befehl |
|---|---|---|
| Home-Screen | `Cmd+1` | `cliclick kd:cmd kp:1 ku:cmd` |
| App-Switcher | `Cmd+2` | `cliclick kd:cmd kp:2 ku:cmd` |
| Suche | `Cmd+3` | `cliclick kd:cmd kp:3 ku:cmd` |
| Zurück | `Cmd+[` | `cliclick kd:cmd kp:openbracket ku:cmd` |
| Screenshot | `Cmd+S` | `cliclick kd:cmd kp:s ku:cmd` |
| Lautstärke + | `Cmd+Pfeil hoch` | – |

## Beispiel-Workflows mit Codex

**WhatsApp-Nachricht senden:**
```bash
codex "Aktiviere iPhone Mirroring, drück Cmd+3 für Suche, tippe 'WhatsApp', 
       drück Enter, warte 2 Sek, mach Screenshot, finde Mamas Chat, klick drauf, 
       tippe 'Bin gleich da', drück Enter"
```

**App-Daten extrahieren:**
```bash
codex "Mach Screenshot vom iPhone-Mirroring-Fenster, lies alle 
       Notification-Banner aus, schreib sie in /tmp/notifications.json"
```

## Troubleshooting Teil 2

| Problem | Lösung |
|---|---|
| `cliclick` macht nichts | Bedienungshilfen-Berechtigung für Terminal/Codex aktivieren |
| Screenshot ist schwarz | iPhone-Mirroring braucht "Screen Recording"-Berechtigung |
| Codex weiß nicht, wo geklickt wird | Vision-Modell verwenden (gpt-4o oder o3 mit Bild-Input) |
| Tastatur-Shortcuts kommen nicht durch | iPhone-Mirroring-Fenster muss fokussiert sein – erst `osascript -e 'tell app "iPhone Mirroring" to activate'` |
| Klicks landen falsch | Window-Position abfragen, Mauskoordinaten relativ zum Fenster berechnen |

---

# Quellen & Weiterführendes

## iPhone Mirroring Bypass
- [Pauli1Go/iphone-mirroring-eu-enabler](https://github.com/Pauli1Go/iphone-mirroring-eu-enabler) – Mac-Side-Patch (83⭐)
- [Pauli1Go/iphone-mirroring-eu-enabler-loop](https://github.com/Pauli1Go/iphone-mirroring-eu-enabler-loop) – Loop-Daemon für macOS 26 (18⭐)
- [theapplewiki.com/wiki/Eligibility](https://theapplewiki.com/wiki/Eligibility) – Technische Details zur Eligibility-Plist
- [MacRumors – Apple und EU iPhone Mirroring (Juni 2025)](https://www.macrumors.com/2025/06/18/apple-on-iphone-mirroring-still-not-in-eu/)

## OpenAI Codex / Computer Use
- [OpenAI Codex CLI Docs](https://github.com/openai/codex)
- [cliclick – CLI für Maus/Tastatur auf macOS](https://github.com/BlueM/cliclick)
- [OpenAI Vision API](https://platform.openai.com/docs/guides/vision)
- [Anthropic Computer Use](https://docs.anthropic.com/en/docs/build-with-claude/computer-use) – Alternative mit nativer GUI-Steuerung

## Lizenz
MIT – Anleitung darf frei kopiert, geändert und weiterverteilt werden.

## Hinweis
Diese Anleitung dokumentiert öffentlich bereits verfügbare Methoden. Alle hier beschriebenen Bypasses existieren in mehreren öffentlichen Repos mit hunderten Stars. Apple hat (Stand Mai 2026) keine rechtlichen Schritte gegen diese Repos unternommen.
