#!/usr/bin/env sh
# EVE Canary Installer fuer Linux und macOS (Gegenstueck zu install.ps1).
# macOS ist EXPERIMENTELL. Autostart (launchd) und Zwischenablage (pbpaste)
# stammen von NetManDE, siehe Pull Request 1.
# Aufruf:  curl -fsSL <repo>/install.sh | sh
set -eu

REPO="${CANARY_REPO:-https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main}"
DIR="${CANARY_DIR:-${XDG_DATA_HOME:-$HOME/.local/share}/eve-canary}"

# Linux oder macOS? Danach richtet sich, wohin der Starter kommt und was am
# Ende auf dem Schirm steht. uname statt einer Umgebungsvariablen, das ist
# ueberall vorhanden.
SYS="$(uname -s 2>/dev/null || echo unbekannt)"
MAC=""
if [ "$SYS" = "Darwin" ]; then
  MAC=1
  # Auf dem Mac gehoert so etwas nach Library/Application Support, nicht in
  # einen XDG-Ordner. Wer CANARY_DIR selbst setzt, behaelt seine Wahl.
  [ -n "${CANARY_DIR:-}" ] || DIR="$HOME/Library/Application Support/EVE-Canary"
fi

echo ""
echo "  EVE Canary wird installiert"
echo ""

PY=""
for c in python3 python; do
  if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(0 if sys.version_info[0]==3 else 1)' 2>/dev/null; then
    PY="$c"
    break
  fi
done
if [ -z "$PY" ]; then
  echo "  Python 3 wurde nicht gefunden."
  if [ -n "$MAC" ]; then
    echo "  Am schnellsten mit den Kommandozeilen-Tools von Apple:"
    echo "    xcode-select --install"
    echo "  Alternativ mit Homebrew (brew install python3) oder direkt von"
    echo "    https://www.python.org/downloads/macos/"
  else
    echo "  Bitte ueber die Paketverwaltung installieren, zum Beispiel:"
    echo "    Ubuntu/Debian:  sudo apt install python3"
    echo "    Fedora:         sudo dnf install python3"
    echo "    Arch:           sudo pacman -S python"
  fi
  echo "  Danach diesen Befehl noch einmal ausfuehren."
  exit 1
fi
echo "  Python gefunden ($PY)"

if command -v curl >/dev/null 2>&1; then
  DL='curl -fsSL -o'
elif command -v wget >/dev/null 2>&1; then
  DL='wget -q -O'
else
  echo "  Weder curl noch wget gefunden. Bitte eines davon installieren."
  exit 1
fi

# Diese Liste MUSS alle Datendateien aus FILES in release.py enthalten, sonst
# startet eine frische Installation mit weniger Erkennung als eine aktualisierte.
# release.py prueft das vor jeder Veroeffentlichung und bricht sonst ab.
FILES="eve_dashboard.py ore_types.json ore_refine.json eve_map.json npc_factions.json site_sigs.json mining_tools.json mission_sigs.json mission_items.json mission_fingerprints.json market_types.json gank_groups.json skill_plan.json refine_items.json dscan_types.json guide_start.json README_INSTALL.md start_dashboard.sh"

# Erst vollstaendig in einen Temp-Ordner laden, dann ans Ziel verschieben, damit
# ein abgebrochener Download keine halbe Installation hinterlaesst.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM

# Bevorzugt vom GitHub-Release laden: nur dort zaehlt GitHub die Downloads.
# Klappt das nicht, geht es ueber raw weiter, die Installation haengt nicht daran.
RELBASE=""
if $DL "$TMP/version.json" "$REPO/version.json" 2>/dev/null; then
  SLUG=$(sed -n 's/.*"repo"[^"]*"\([^"]*\)".*/\1/p' "$TMP/version.json")
  TAG=$(sed -n 's/.*"tag"[^"]*"\([^"]*\)".*/\1/p' "$TMP/version.json")
  [ -n "$SLUG" ] && [ -n "$TAG" ] && RELBASE="https://github.com/$SLUG/releases/download/$TAG"
  rm -f "$TMP/version.json"
fi

for f in $FILES; do
  got=""
  if [ -n "$RELBASE" ] && $DL "$TMP/$f" "$RELBASE/$f" 2>/dev/null && [ -s "$TMP/$f" ]; then
    got=1
  elif $DL "$TMP/$f" "$REPO/$f" && [ -s "$TMP/$f" ]; then
    got=1
  fi
  if [ -z "$got" ]; then
    echo ""
    echo "  Download fehlgeschlagen bei: $f"
    echo "  Es wurde nichts installiert. Bitte Internetverbindung pruefen."
    exit 1
  fi
  echo "  geladen: $f"
done

# Laeuft schon eine Canary? Dann JETZT beenden, vor dem Austausch der Dateien.
# Sonst haelt der alte Prozess Port 8765 und bedient weiter aus dem SPEICHER,
# waehrend der neu gestartete nicht an den Port kommt. Fuer den Nutzer sieht es
# aus, als haette das Update nichts bewirkt.
ALT=""
if command -v lsof >/dev/null 2>&1; then
  # Nur wer auf dem Port LAUSCHT. Ohne die Einschraenkung steht auch der
  # Browser mit offenem Dashboard in der Liste und wuerde mit beendet.
  ALT="$(lsof -ti tcp:8765 -sTCP:LISTEN 2>/dev/null || true)"
elif command -v fuser >/dev/null 2>&1; then
  ALT="$(fuser 8765/tcp 2>/dev/null | tr -d ' ' || true)"
fi
if [ -n "$ALT" ]; then
  for p in $ALT; do
    kill "$p" 2>/dev/null || true
  done
  sleep 2
  for p in $ALT; do
    kill -9 "$p" 2>/dev/null || true
  done
  echo "  laufende Canary beendet"
fi

mkdir -p "$DIR"
for f in $FILES; do
  mv -f "$TMP/$f" "$DIR/$f"
done
chmod +x "$DIR/start_dashboard.sh"

if [ -n "$MAC" ]; then
  # Der Mac kennt keine .desktop-Dateien. Eine .command-Datei auf dem
  # Schreibtisch ist das naechstliegende: doppelklicken oeffnet das Terminal
  # und startet Canary, ohne dass jemand einen Pfad eintippen muss.
  START="$HOME/Desktop/EVE Canary.command"
  cat > "$START" <<EOF
#!/bin/sh
cd "$DIR" && ./start_dashboard.sh
EOF
  chmod +x "$START"
else
  # Startmenue-Eintrag (XDG). Funktioniert in GNOME, KDE, XFCE gleichermassen.
  APPS="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  mkdir -p "$APPS"
  cat > "$APPS/eve-canary.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=EVE Canary
Comment=Mining- und Missions-Dashboard fuer EVE Online
Exec="$DIR/start_dashboard.sh"
Path=$DIR
Terminal=false
Categories=Game;Utility;
EOF
  command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS" 2>/dev/null || true
fi

echo ""
echo "  Fertig. Canary liegt in: $DIR"
if [ -n "$MAC" ]; then
  echo "  Start ueber 'EVE Canary' auf dem Schreibtisch, per Doppelklick oder"
  echo "  ueber Spotlight (cmd+Leertaste, Namen tippen), oder:"
  echo "    $DIR/start_dashboard.sh"
  echo ""
  echo "  macOS ist EXPERIMENTELL. Autostart und Zwischenablage-Erkennung sind"
  echo "  vorhanden, den Autostart schaltest du in den Optionen ein."
  echo "  Beim ersten Doppelklick fragt der Mac, ob die Datei ausgefuehrt"
  echo "  werden darf, das ist normal."
  echo "  Canary sucht die Logs unter ~/Documents/EVE/logs/Gamelogs. Wird dort"
  echo "  nichts gefunden, den Pfad in den Optionen eintragen."
  echo "  Laeuft etwas schief: bitte melden, dann wird es besser."
else
  echo "  Start ueber das Startmenue (EVE Canary) oder:"
  echo "    $DIR/start_dashboard.sh"
  echo ""
  echo "  Hinweis: EVE laeuft unter Linux ueber Proton/Wine. Canary sucht die"
  echo "  Logs in den Steam- und Wine-Praefixen selbst. Wird nichts gefunden,"
  echo "  den Pfad in den Optionen eintragen (Ordner 'Gamelogs')."
fi
echo ""

# Zaehlmarke fuer macOS. Linux und macOS laden denselben Starter, in der
# Statistik waren sie deshalb nicht zu trennen und macOS lief unsichtbar unter
# "Linux" mit. Hier wird EINE leere Datei geholt, mehr nicht: kein Wert, keine
# Kennung, kein Name. Allein die Downloadzahl dieser Datei sagt spaeter, wie
# viele Installationen auf einem Mac laufen. Schlaegt es fehl, ist das egal,
# die Installation haengt nicht daran.
if [ -n "$MAC" ]; then
  JAHR="$(date -u +%Y 2>/dev/null || echo 2026)"
  $DL /dev/null "https://github.com/Eve-Online-Askend/eve-canary/releases/download/stats-$JAHR/mac-$JAHR.json" >/dev/null 2>&1 || true
fi

cd "$DIR"
exec ./start_dashboard.sh
