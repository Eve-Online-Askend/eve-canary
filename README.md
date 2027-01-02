# EVE Canary 🐤

**Der Kanarienvogel im Bergwerk**: ein lokales Live-Dashboard für EVE Online.
Es liest die Spiel-Logs deines Clients, warnt bevor es teuer wird, und zeigt
live, was dein Abend wirklich bringt. Läuft auf deinem eigenen Rechner, ohne
Konto, ohne Cloud.

*A local live dashboard for EVE Online, reading your game logs. Your statistics
stay on your machine. The dashboard speaks German and English, the homepage
also French and Russian.*

**Homepage & Details:** https://eve-online-askend.github.io/eve-canary/ ·
**Discord:** https://discord.gg/YZ7HZpX4n9

## Was es kann

- 🎓 **Anfänger Guide**: Neu in EVE? Canary führt dich Schritt für Schritt
  durch den ersten Monat. Mit Bildern, Schiffen zum Nachbauen, einem kleinen
  Wörterbuch und Links zu Kanälen, wo du fragen kannst. Mit EVE Login hakt
  Canary viele Schritte selbst ab. Im Anfänger Modus siehst du nur den Guide
  und die Live Anzeige.
- ⛏ **Mining live**: Erz, m³/h, ISK-Wert je Handelsplatz, Kompression,
  Laderaum-Schätzung, Bonus-Erkennung. Je Charakter, Multiboxing-tauglich,
  mit eigener Karten-Reihenfolge und einstellbarer Kartenbreite.
- 🚨 **Alarme mit Sprachausgabe**: Spieler-Angriff (Eigenbeschuss der eigenen
  Charaktere ausgenommen), Asteroid leer, Frachtraum voll, Drohnen inaktiv,
  Laser aus, Mining-Stillstand.
- 🩸 **Blutspur**: Gank-Rudel-Radar aus dem öffentlichen Killmail-Feed, mit
  Ego-Karte, bekannten Gank-Gruppen und Annäherungs-Warnung.
- 🎯 **Missionen**: Erkennung über Gegner, Funk, Fracht und Fingerabdruck,
  mit Genauigkeit in Prozent, Fraktions-Tipp (was schießen, was tanken),
  EWAR-Profil, verifizierten Belohnungen und Loot-Erfassung.
- 🌀 **Abyss**: Durchgänge mit Stufe und Wetter, Uhr gegen die 20-Minuten-Grenze,
  Export zum Teilen.
- 💼 **Job-Börse**: öffentliche Freelance-Aufträge mit Erz-Bezug, gruppiert je
  Sorte, umgerechnet auf die eigene Förderrate, mit Warnung vor Fallen-Sätzen.
- 💎 **Erz-Schatzkammer & Verwertungs-Berater**: Bestand in den Stationen und
  was sich mehr lohnt, roh verkaufen, komprimiert verkaufen oder raffinieren.
- 🧾 **Wallet Buddy**: Handelsbilanz mit FIFO-Gewinn, Gebühren und Steuern,
  Einnahmen und Ausgaben je Kategorie (mit EVE-Login).
- 🪐 **Planetary Industry**: Extraktor-Abläufe, Lagerwert, Produkte und
  Ertragsprognose (mit EVE-Login).
- 🕑 **Verlauf, Steckbrief, Statistik**: der Tag als Zeitstrahl, Spielstil-Radar
  je Charakter, 30 Tage und Gesamt, Spielzeit über alle Clients.
- 🎥 **OBS-Stream-Overlay**: Rollen je Charakter (Mining, Mission, PvP), Schaden
  raus und rein, Kill-Zähler mit zerstörten und verlorenen ISK, ESI-Haken,
  Downtime-Countdown, Flottensumme. Dazu ein Always-on-top-Mini-Overlay.
- 📦 **Beute-Rechner & ISKray**: Frachtraum vorher gegen nachher, und ein
  Preisrechner für alles, was sich kopieren lässt.
- 🔒 **Lokal und EULA-konform**: Grundlage sind die Text-Logs des Clients,
  Client-Sprache egal, kein Konto nötig. Geschrieben wird nur auf deinen Klick
  (EVE-Einstellungen kopieren oder zurückspielen). Der EVE-Login ist optional,
  bringt Zusatzdaten (Wallet, Bestände, Planeten) und kann auf Klick Fenster
  öffnen und Wegpunkte setzen. Was nach außen geht, steht in der
  [Installationsanleitung](README_INSTALL.md).

## Installation

Ein Befehl, mehr nicht. Unter Windows wird Python bei Bedarf mitinstalliert. Linux und macOS brauchen ein vorhandenes Python 3.

**Windows** (PowerShell):

```
irm https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main/install.ps1 | iex
```

**Linux** (EVE über Steam/Proton oder Wine) und **macOS** (experimentell):

```
curl -fsSL https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main/install.sh | sh
```

Canary findet den Log-Ordner selbst, auch im Wine-Präfix. Details und
Handarbeit-Variante: [README_INSTALL.md](README_INSTALL.md).

## Updates

Der Versions-Chip im Kopf zeigt, ob du aktuell bist. Ein Klick installiert,
Canary startet sich selbst neu, auch das OBS-Overlay lädt sich danach von
allein. Wer mag, schaltet in den Optionen das Auto-Update ein, dann hält sich
Canary selbst aktuell. Geladen wird nur aus diesem Repository,
und der neue Code wird vor dem Einspielen geprüft.

## Mitmachen

Meldungen und Ideen kommen aus der Community und stehen oft noch am selben Tag
als Release im [Changelog](changelog.json), mit Namensnennung. Der kürzeste
Weg ist der Discord oben, für Missionsdaten gibt es ein
[eigenes Formular](https://eve-online-askend.github.io/eve-canary/mission.html).
