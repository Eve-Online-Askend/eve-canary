# EVE Canary 🐤: Installation

Der Kanarienvogel im Bergwerk: ein lokales Dashboard, das die EVE-Online-Logdateien auswertet: Mining, ISK,
Kompression, Schaden, Historie. Dazu Alarme bei Spieler-Angriffen, leeren
Asteroiden, vollem Frachtraum und Mining-Stillstand. Läuft komplett auf deinem
Rechner, ohne Anmeldung und ohne Konto, EULA-konform. Grundlage sind die
Text-Logs, die der EVE-Client selbst schreibt. Der EVE-Login ist optional.

## Schnellinstallation (empfohlen)

Windows-Taste druecken, "PowerShell" tippen, oeffnen und diesen einen Befehl
einfuegen:

```
irm https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main/install.ps1 | iex
```

Das war alles. Der Installer prueft Python (und installiert es notfalls
automatisch), laedt Canary nach `%LOCALAPPDATA%\EVE-Canary`, legt eine
Desktop-Verknuepfung "EVE Canary" an und startet das Dashboard. Updates kommen
danach wie gewohnt ueber den eingebauten Auto-Updater.

Wer lieber von Hand installiert, folgt den nächsten beiden Abschnitten.

## Linux (EVE über Steam/Proton oder Wine)

Ein Terminal öffnen und diesen Befehl einfügen:

```
curl -fsSL https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main/install.sh | sh
```

Canary landet in `~/.local/share/eve-canary`, bekommt einen Startmenü-Eintrag
"EVE Canary" und startet danach direkt. Gebraucht wird nur Python 3, das bei den
meisten Distributionen ohnehin dabei ist. Anders als unter Windows installiert
der Befehl Python nicht selbst. Das gilt auch für macOS.

Den Log-Ordner sucht Canary selbst. Unter Linux schreibt EVE nicht nach
`~/Dokumente`, sondern ins Wine-Präfix, bei Steam also zum Beispiel nach
`~/.steam/steam/steamapps/compatdata/8500/pfx/drive_c/users/steamuser/Documents/EVE/logs/Gamelogs`.
Durchsucht werden alle Steam-Bibliotheken (auch Flatpak, Snap und zweite
Festplatten) sowie `~/.wine` und die Lutris-Präfixe unter `~/Games`. Gibt es
mehrere Treffer, gewinnt der mit dem jüngsten Log. Wird nichts gefunden, den
Pfad einfach in den Optionen eintragen.

Zwei Unterschiede zu Windows: der automatische Local-Scan über die
Zwischenablage gibt es dort nicht (Namen von Hand in den Intel-Tab einfügen
funktioniert weiter), und der Autostart läuft über eine `.desktop`-Datei in
`~/.config/autostart`. Beide Schalter blendet Canary aus, wenn die Plattform sie
nicht kann.

## Wo liegt Canary und wie starte ich es wieder?

- Der Installer fragt nach dem Zielordner. Enter uebernimmt den Vorschlag
  `%LOCALAPPDATA%\EVE-Canary` (also `C:\Benutzer\DEINNAME\AppData\Local\EVE-Canary`),
  oder du tippst einen eigenen Pfad ein, zum Beispiel `D:\Spiele\EVE-Canary`.
- Nach einem Windows-Neustart einfach die **Desktop-Verknuepfung "EVE Canary"**
  doppelklicken, oder Windows-Taste druecken, "EVE Canary" tippen, Enter.
- Bequemer: In den Canary-Optionen (Zahnrad) unter **System** den Haken
  **"beim Windows-Start automatisch mitstarten"** setzen. Dann laeuft Canary
  nach jedem Neustart still im Hintergrund und ist sofort unter
  http://localhost:8765 erreichbar.

## Deinstallieren

Im Canary-Ordner liegt **uninstall.ps1**. Rechtsklick darauf -> "Mit PowerShell
ausfuehren", oder in einer PowerShell:

```
powershell -ExecutionPolicy Bypass -File uninstall.ps1
```

Das beendet Canary, entfernt den Autostart und beide Verknuepfungen und fragt,
ob der Ordner (inkl. Statistik und Einstellungen) geloescht werden soll. Mit
`-KeepData` bleiben Ordner und Daten erhalten und nur Autostart/Verknuepfungen
gehen weg. Von Hand sind es diese vier Stellen: der Installationsordner, die
Desktop- und Startmenue-Verknuepfung "EVE Canary" und die Datei
`EVE-Canary-Autostart.vbs` im Autostart-Ordner (`shell:startup`).

## Voraussetzungen

1. **Windows** mit EVE Online
2. **Python 3** (kostenlos): https://www.python.org/downloads/
   - Beim Installieren unbedingt **"Add Python to PATH"** anhaken!
   - Keine weiteren Pakete nötig, das Dashboard nutzt nur die Standardbibliothek.
3. Das Spielprotokoll schreibt EVE von selbst, dafür gibt es nichts einzuschalten.
   Melde dich einmal mit deinem Charakter im Spiel an, dann findet Canary die
   Datei. Für die System-Anzeige liest Canary die Chatlogs (Esc, "Audio & Chat",
   „Chat in Datei protokollieren").

## Installation

1. Den Ordner herunterladen: auf
   https://github.com/Eve-Online-Askend/eve-canary den Knopf "Code" und dann
   "Download ZIP" wählen. Das ZIP entpacken (z. B. nach `C:\EVE-Dashboard`).
2. Doppelklick auf **`start_dashboard.bat`**
3. Der Browser öffnet sich automatisch mit http://localhost:8765
4. Fertig. Beim ersten Start werden alle vorhandenen Logs eingelesen.

Der Gamelog-Ordner (`Dokumente\EVE\logs\Gamelogs`) wird automatisch gefunden,
auch bei OneDrive-Dokumenten. Falls nicht: Pfad in `config.json` unter
`"log_dir"` eintragen (die Datei entsteht nach dem ersten Start).

## Erste Schritte

- **⚙ Optionen**: Datenbasis wählen (alle alten Logs auswerten oder erst ab
  jetzt zählen), ISK-Ziel setzen, Watchlist pflegen, Backup erstellen.
- **Einmal in die Seite klicken** nach dem Öffnen, erst danach darf der
  Browser Warntöne abspielen.
- **◱ Overlay**: schwebendes Always-on-top-Fenster über dem EVE-Client
  (in Chrome und Edge klickbar, in Firefox ab Version 153 als Bild; EVE im
  Fenster-/randlosen Modus).
- **Desktop-Benachrichtigungen** in den Optionen erlauben, wenn gewünscht.

## 🚦 Bedrohungs-Ampel (Intel-Tab)

Stuft Piloten aus dem Local automatisch ein, über öffentliche APIs (zKillboard
+ ESI), ganz ohne Login: 🔴 Ganker-Verdacht (Miner-Kills, Outlaw-Sec-Status,
junger Char mit frischen Kills) · 🟡 PvP-aktiv · 🟢 unauffällig.

- **Local-Scan:** Im EVE-Local in die Mitgliederliste klicken → Strg+A →
  Strg+C → im Intel-Tab einfügen → Scannen.
- **Auto-Scan (empfohlen):** Checkbox im Intel-Tab aktivieren. Dann genügt
  Strg+A/C im Spiel, Canary erkennt die kopierte Liste selbst und alarmiert
  bei 🔴 sogar, wenn das Dashboard im Hintergrund liegt. (Die Zwischenablage
  wird nur lokal gelesen; nur erkannte Pilotennamen werden nachgeschlagen.)
- Zusätzlich automatisch: Wer dich angreift oder im Local schreibt, wird im
  Hintergrund eingestuft. Angreifer melden sich ab 🟡, Sprecher nur bei 🔴.
- Ergebnisse werden 12 h zwischengespeichert (Tabelle `threat` in der lokalen DB).

## EVE-Login (ESI): optional, für Automatik-Features

Mit dem offiziellen EVE-Login liest Canary zusätzlich: aktuelles
Schiff, Heavy Water im Laderaum inkl. Kern-Typ (für die „reicht bis…"-Anzeige
bei Orca/Porpoise), den Wallet-Stand, Portrait und Missions-Einnahmen. Ohne ESI
funktioniert alles andere ganz normal; Heavy Water lässt sich dann per ⛽ manuell setzen.

**Kein Setup nötig.** In den Optionen unter „EVE-Account verbinden" auf
**„🔑 Mit EVE-Account verbinden"** klicken, im EVE-Login den Charakter wählen,
fertig. Für weitere Charaktere (auch andere Accounts) einfach wiederholen; auf
der Login-Seite ggf. „Switch accounts" nutzen.

Sicherheit: offizieller CCP-OAuth-Login (PKCE). Canary sieht nie dein Passwort,
die Zugangs-Tokens bleiben lokal in `config.json`. Unter Windows stehen sie dort
verschlüsselt (Windows DPAPI, lesbar nur für dein Windows-Konto auf diesem
Rechner). Unter Linux und macOS stehen sie im Klartext, die Datei ist dann nur
für deinen Benutzer lesbar (Rechte 600). Wer die `config.json` auf einen anderen
Rechner oder in ein anderes Konto mitnimmt, verbindet seine Charaktere dort neu.
Dasselbe gilt beim Zurückgehen auf Canary 3.5.6 oder älter. Mit allen Rechten bis auf
zwei liest Canary nur. Die zwei Ausnahmen wirken nur auf deinen Klick:

- im Client ein Markt- oder Info-Fenster öffnen
- eine Route als Wegpunkte in den Client schreiben. Das ersetzt die bisherige
  Route. Den Autopiloten startet Canary nicht.

Zugriff jederzeit widerrufbar unter
https://community.eveonline.com/support/third-party-applications/

Fortgeschritten: Wer lieber seine eigene ESI-App nutzt, trägt deren Client-ID
in den Optionen unter „Eigene ESI-App verwenden" ein (Callback
`http://localhost:8765/sso/callback`).

## Was Canary ändern kann

Unter den EVE-Einstellungen kann Canary auf deinen Klick Einstellungen von
einem Charakter auf andere kopieren oder eine Sicherung zurückspielen. Dabei
schreibt es in die Einstellungsdateien von EVE. Vorher wird der Ordner gesichert,
und bei laufendem EVE ist beides gesperrt.

## Was nach außen geht

Wie bei jeder Abfrage im Internet sieht die Gegenseite deine IP-Adresse.

- **GitHub:** Update-Prüfung, Updates, fehlende Datendateien, die Liste der
  Gank-Gruppen und leere Zähldateien (abschaltbar; die Freigabe von Erz- und
  Kampfzahlen ist standardmäßig aus).
- **EVE ESI und Login (CCP):** Serverstatus, Gefahrenlage der Systeme,
  Job-Börse, Marktpreise, Namen von Systemen und Gegenständen und Pilotennamen
  zum Nachschlagen (Angreifer, Sprecher im Local, gescannte Listen, deine
  eigenen Charaktere). Mit EVE-Login auch deine Charakterdaten.
- **sde.evetech.net (CCP):** Nummern von Gegenständen, Systemen, Planeten,
  Stationen und PI-Fabriken, um deren Stammdaten zu holen.
- **zKillboard:** Piloten-IDs für die Bedrohungs-Ampel, bei eingeschalteter
  Blutspur die Kills deiner Regionen.
- **killmail.stream:** nur bei eingeschalteter Blutspur, mit einer zufälligen
  Warteschlangen-Kennung.
- **market.fuzzwork.co.uk:** Gegenstands-IDs und Region, für Preise.
- **images.evetech.net:** dein Browser lädt Portraits, Logos und Icons.

## Wenn etwas nicht läuft: Diagnose

Canary meldet Probleme mit einem kurzen Code, zum Beispiel `CN-LOG-02`. Der Code
steht im Konsolenfenster und unten in den ⚙ Optionen unter „System & Daten".

**So schickst du den Fehler weiter:** ⚙ Optionen öffnen, auf
**„🩺 Diagnose kopieren"** klicken, der Bericht liegt dann in der
Zwischenablage. Einfach in den Canary-Kanal im Discord einfügen. Der Bericht
enthält Version, Betriebssystem, Log-Ordner, Zählerstände und die letzten
Fehler, aber keine Charakternamen und keine Zugangsdaten.

| Code | Bedeutung |
|---|---|
| `CN-LOG-01` | Kein Log-Ordner eingestellt |
| `CN-LOG-02` | Log-Ordner existiert nicht |
| `CN-LOG-03` | Ordner gefunden, aber keine Gamelogs darin (meist der falsche Unterordner) |
| `CN-LOG-04` | Logdatei nicht lesbar, fehlende Rechte |
| `CN-LOG-05` | Fehler beim Einlesen der Logs |
| `CN-CHAT-01` | Chatlogs nicht lesbar, die Systemanzeige fällt dann aus |
| `CN-CHAT-02` | NPC-Funk aus älteren Chatlogs nicht lesbar, die Missionserkennung ist eingeschränkt |
| `CN-DB-01` | Datenbankfehler |
| `CN-DB-02` | Einsatz mit unmöglicher Dauer verworfen |
| `CN-DB-03` | Einsatz umschloss mehrere Abyss-Durchgänge, verworfen |
| `CN-DB-04` | Spalte in der Datenbank ließ sich nicht anlegen, beim nächsten Start neuer Versuch |
| `CN-DB-05` | Verlust oder Systembesuch nicht speicherbar |
| `CN-DB-06` | Besuchsliste ließ sich nicht aus alten Logs nachtragen |
| `CN-NET-01` | Marktpreise nicht abrufbar, meist nur die Internetverbindung |
| `CN-NET-02` | EVE-Serverstatus nicht abrufbar |
| `CN-NET-03` | Gefahrenlage der Systeme nicht abrufbar |
| `CN-NET-04` | Freelance-Jobs nicht abrufbar |
| `CN-NET-05` | Zählmarke, Statistik oder Gank-Liste nicht von GitHub abrufbar, Updates meldet `CN-UPD-01` |
| `CN-ESI-01` | ESI-Abfrage fehlgeschlagen, Token evtl. abgelaufen |
| `CN-ESI-02` | ESI-Tempolimit erreicht. Canary wartet die von CCP vorgegebene Zeit und fragt dann von selbst weiter |
| `CN-INTEL-01` | Bedrohungs-Abfrage fehlgeschlagen |
| `CN-CLIP-01` | Zwischenablage nicht lesbar |
| `CN-UPD-01` | Update fehlgeschlagen |
| `CN-UPD-02` | Update abgelehnt, weil eine Prüfsumme nicht stimmt. Es wurde nichts ersetzt, später erneut versuchen. |
| `CN-DATA-01` | Datendatei fehlt oder ist unbrauchbar und ließ sich nicht nachladen |
| `CN-SET-01` | EVE-Einstellungen nicht lesbar oder nicht gefunden |
| `CN-SET-02` | EVE-Einstellungen nicht schreibbar |
| `CN-CFG-01` | Einstellungen nicht speicherbar, Ordner schreibgeschützt oder Platte voll |
| `CN-CFG-02` | `config.json` war nicht lesbar. Canary läuft mit Vorgaben, das Original liegt als `config.json.kaputt-…` daneben |
| `CN-CFG-03` | Gespeicherte EVE-Anmeldung nicht lesbar (z. B. `config.json` von einem anderen Rechner): einmal neu mit EVE verbinden. Die gespeicherten Daten bleiben erhalten |
| `CN-SRV-01` | Interner Fehler, bitte melden |
| `CN-SRV-02` | IPv6-Zugang nicht startbar. `localhost` bleibt langsam, dann `127.0.0.1` nutzen |
| `CN-PACK-01` | Blutspur: Abfrage bei zKillboard fehlgeschlagen |
| `CN-PACK-02` | Blutspur: Sternenkarte fehlt oder System nicht gefunden |
| `CN-PACK-03` | Blutspur: Fehler im Radar oder in seiner Simulation |

Die drei häufigsten sind harmlos: `CN-NET-01` heißt meistens nur, dass gerade
kein Internet da war, `CN-ESI-01` verschwindet nach einem neuen EVE-Login, und
`CN-LOG-03` bedeutet fast immer, dass der Pfad auf `logs` statt auf
`logs/Gamelogs` zeigt.

## Andere Client-Sprachen

Mining, Kompression, Schaden, Gegner, Bounties und Modul-Meldungen erkennt Canary
**sprachunabhängig**, die hängen an Zahlen, Farbcodes und den englischen Namen in
den `hint`-Tags. Deutsch und Englisch sind vollständig abgedeckt.

Vier Meldungen stehen aber als reiner Fließtext im Log und brauchen pro Sprache
ein Muster: Frachtraum voll, Drohnen müssen abladen, Abdocken und Handel. Fehlen
die, läuft alles Übrige normal weiter, nur der Trip wird beim Abdocken nicht
zurückgesetzt.

Nachtragen geht ohne neue Version, in `config.json`:

```json
"log_texts": {
  "undock": ["Désamarrage"],
  "cargo_full": ["la soute est pleine"]
}
```

Die exakten Sätze musst du nicht raten: In den ⚙ Optionen auf
**„🩺 Diagnose kopieren"** klicken. Der Bericht zeigt unter „Sprachmuster", ob
die eingebauten Muster greifen, und listet darunter die unerkannten Meldungen im
Originalwortlaut. Schick den Bericht gern weiter, dann wandern die Muster fest
ins Programm.

## Hinweise

- Marktpreise kommen von CCP (ESI) und market.fuzzwork.co.uk (öffentlich, kein
  Login). Ohne Internet läuft alles weiter, nur ohne ISK-Bewertung.
- Alle Daten bleiben lokal in `dashboard.db`. Backup = Ordner kopieren,
  zusätzlich landen automatische Backups in `backups\`.
- Client-Sprache: Deutsch und Englisch komplett; andere Sprachen funktionieren
  bei Mining/Kampf/Kompression ebenfalls (sprachunabhängige Erkennung), nur
  einzelne Warnungen (Frachtraum voll, Drohnen verladen) brauchen Textmuster,
  erweiterbar in `eve_dashboard.py` (`CARGO_FULL_TEXTS` / `DRONE_UNLOAD_TEXTS`).
- Das schwarze Konsolenfenster offen lassen (minimieren geht). Beenden: das
  Fenster schließen.
