# -*- coding: utf-8 -*-
"""
Rechnet stats.json neu aus, fuer den CI-Cronjob (.github/workflows/stats.yml).

Portiert dieselbe Rechnung wie stats_build() in eve-live-dashboard/release.py,
nur ohne die lokale Zwei-Repo-Struktur und ohne git-credential-Zugriff: hier
kommt der Token vom Workflow (GITHUB_TOKEN), das Schreiben und Pushen macht
der Workflow selbst per git.
"""
import json
import os
import re
import time
import urllib.error
import urllib.request
from pathlib import Path

REPO_SLUG = "Eve-Online-Askend/eve-canary"
REPO = Path(__file__).resolve().parents[2]


def api(url, token=None):
    head = {"Accept": "application/vnd.github+json", "User-Agent": "canary-stats-ci"}
    if token:
        head["Authorization"] = "Bearer " + token
    req = urllib.request.Request(url, headers=head)
    with urllib.request.urlopen(req, timeout=60) as r:
        raw = r.read()
        return json.loads(raw) if raw else {}


def ping_release(token, tag):
    try:
        return api(f"https://api.github.com/repos/{REPO_SLUG}/releases/tags/{tag}", token)
    except urllib.error.HTTPError as e:
        if e.code == 404:
            return None
        raise


def ping_assets(rel, token=None):
    if not rel:
        return {}
    out, page = {}, 1
    while True:
        got = api(f"https://api.github.com/repos/{REPO_SLUG}/releases/"
                  f"{rel['id']}/assets?per_page=100&page={page}", token)
        for a in got:
            out[a["name"]] = a
        if len(got) < 100:
            return out
        page += 1


def stats_build(token=None):
    rels, seite = [], 1
    while seite <= 4:
        teil = api(f"https://api.github.com/repos/{REPO_SLUG}/releases"
                   f"?per_page=100&page={seite}", token)
        rels += teil
        if len(teil) < 100:
            break
        seite += 1
    vers = [r for r in rels if re.match(r"^v\d", r.get("tag_name", ""))]
    # Eine LEERE Liste ist ein API-Fehler, keine Auskunft: am 15.08.2026
    # lieferte /releases stundenlang [], waehrend /releases/latest und /tags
    # dieselben Releases sauber kannten (GitHub-Indexierung nach vielen
    # Releases an einem Tag). Ohne diese Pruefung wurde daraus "0 Downloads".
    if not vers:
        raise RuntimeError("Releases-Liste kam leer zurueck, Zaehlung abgebrochen")

    def summe(rel, datei):
        return sum(a["download_count"] for a in rel.get("assets", [])
                   if a["name"] == datei)

    # Installationen: diese Dateien stehen nicht in UPDATE_FILES, werden also
    # nur beim Einrichten geholt und nie bei einem Update.
    win = sum(summe(r, "start_dashboard.bat") for r in vers)
    # Linux UND macOS laden denselben Starter. Seit v2.58.2 holt der Installer
    # auf einem Mac zusaetzlich eine eigene leere Marke, damit sich beide
    # trennen lassen. Vor diesem Datum installierte Macs stecken weiter in der
    # Linux-Zahl, deshalb wird abgezogen statt geraten.
    lin_ges = sum(summe(r, "start_dashboard.sh") for r in vers)
    mac = 0
    for r in rels:
        if str(r.get("tag_name", "")).startswith("stats-"):
            for a in r.get("assets", []):
                if a["name"].startswith("mac-") and a["name"].endswith(".json"):
                    mac += a["download_count"]
    lin = max(0, lin_ges - mac)
    zeilen = [{"v": r["tag_name"].lstrip("v"), "d": summe(r, "eve_dashboard.py"),
               "t": r["published_at"]} for r in vers]
    mit = [z for z in zeilen if z["d"] > 0]
    neuste = max(zeilen, key=lambda z: z["t"]) if zeilen else None

    aktiv = {"monat": {}, "tag": {}}
    # Ertrags-Klassen: je Monat die Untergrenzen aufsummieren. Jede Meldung
    # zaehlt mindestens die Untergrenze ihrer Klasse, die Summe ist damit ein
    # belegbares MINIMUM und niemals geschoent. Wer nichts freigibt, taucht
    # gar nicht auf, die echte Menge liegt also deutlich hoeher.
    ertrag = {}
    kampf = {}
    monate = []
    for i in range(-2, 1):     # Vormonat, aktueller Monat, Sicherheitsrand
        j = time.gmtime().tm_year * 12 + (time.gmtime().tm_mon - 1) + i
        monate.append(f"{j // 12}-{j % 12 + 1:02d}")
    for tag, ziel in ([(f"stats-{time.strftime('%Y', time.gmtime())}", "monat"),
                       (time.strftime("stats-%Y-%m", time.gmtime()), "tag"),
                       (time.strftime("stats-%Y-%m",
                                      time.gmtime(time.time() - 31 * 86400)), "tag")]
                      + [(f"stats-{m}", "ore") for m in monate]):
        try:
            assets = ping_assets(ping_release(token, tag), token)
        except urllib.error.HTTPError:
            continue
        for name, a in assets.items():
            n = a["download_count"]
            if not n:
                continue
            if ziel == "ore":
                if name.startswith("pve-"):
                    # pve JJJJ MM art grenze
                    teile = name[:-len(".json")].split("-")
                    if len(teile) != 5:
                        continue
                    _, jahr, mon, art, grenze = teile
                    if art not in ("isk", "kills"):
                        continue
                    e = kampf.setdefault(f"{jahr}-{mon}",
                                         {"isk": 0, "kills": 0, "melder": 0})
                    e[art] += int(grenze) * n
                    # Gezaehlt wird an der ISK-Marke: die holt jeder
                    # Melder, die Kill-Marke nur ab hundert Abschuessen.
                    if art == "isk":
                        e["melder"] += n
                    continue
                if not name.startswith("ore-"):
                    continue
                teile = name[:-len(".json")].split("-")   # ore JJJJ MM art grenze
                if len(teile) != 5:
                    continue
                _, jahr, mon, art, grenze = teile
                if art not in ("m3", "isk"):
                    continue
                e = ertrag.setdefault(f"{jahr}-{mon}", {"m3": 0, "isk": 0, "melder": 0})
                e[art] += int(grenze) * n
                if art == "m3":
                    e["melder"] += n
            elif name.startswith("ping-"):
                aktiv[ziel][name[len("ping-"):-len(".json")]] = n
    return {
        "stand": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "installs": {"win": win, "lin": lin},
        "downloads": {
            "total": sum(z["d"] for z in zeilen),
            "versionen": len(mit),
            "latest": {"v": neuste["v"], "d": neuste["d"]} if neuste else None,
            "top": sorted(mit, key=lambda z: -z["d"])[:5]},
        "aktiv": aktiv,
        "ertrag": {k: v for k, v in sorted(ertrag.items()) if v["melder"]},
        "kampf": {k: v for k, v in sorted(kampf.items()) if v["melder"]}}


if __name__ == "__main__":
    token = os.environ.get("GITHUB_TOKEN")
    daten = stats_build(token)
    try:
        alt = json.loads((REPO / "stats.json").read_text(encoding="utf-8"))
        alt_total = int((alt.get("downloads") or {}).get("total") or 0)
    except Exception:
        alt_total = 0
    if alt_total > 0 and not daten["downloads"]["total"]:
        raise SystemExit("Downloads-Zaehlung lieferte 0, stats.json bleibt stehen.")
    (REPO / "stats.json").write_text(
        json.dumps(daten, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"stats.json geschrieben: {daten['installs']['win']} Windows + "
          f"{daten['installs']['lin']} Linux, {daten['downloads']['total']} Downloads, "
          f"aktiv {daten['aktiv']['monat']}")
