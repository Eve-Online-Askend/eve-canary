# EVE Canary Schnellinstallation
# Ein Befehl in PowerShell genuegt:
#   irm https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main/install.ps1 | iex
param(
    [string]$Dir = "",
    [string]$Repo = "https://raw.githubusercontent.com/Eve-Online-Askend/eve-canary/main",
    [switch]$NoStart,
    [switch]$NoShortcut
)
$ErrorActionPreference = "Stop"
# Deutsches Windows bekommt deutsche Texte, alle anderen englische.
$de = $false
try { $de = (Get-UICulture).TwoLetterISOLanguageName -eq "de" } catch {}
function Get-Msg($deutsch, $english) { if ($de) { $deutsch } else { $english } }
# TLS 1.2 explizit erzwingen (aeltere Windows-Defaults scheitern sonst an GitHub)
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}

Write-Host ""
Write-Host "  ================================" -ForegroundColor DarkCyan
Write-Host (Get-Msg "   EVE Canary wird installiert" "   Installing EVE Canary") -ForegroundColor Cyan
Write-Host "  ================================" -ForegroundColor DarkCyan
Write-Host ""

# Installationsordner per Windows-Dialog waehlen
$default = "$env:LOCALAPPDATA\EVE-Canary"
if (-not $Dir) {
    try {
        # Ein Fenster geht nur aus einem STA-Thread. powershell.exe ist STA,
        # pwsh (PowerShell 7) standardmaessig NICHT. Ohne diese Pruefung wirft
        # ShowDialog dort still, und der Nutzer sitzt vor einer Zeile, die ein
        # Fenster ankuendigt, das nie kommt. Der Wurf hier landet im catch
        # unten und damit bei der Eingabe per Tastatur.
        if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
            throw "kein STA-Thread, Fenster nicht moeglich"
        }
        Write-Host (Get-Msg "  Es oeffnet sich ein Fenster zur Ordner-Auswahl ..." "  A window to choose the folder opens ...")
        Write-Host (Get-Msg "  (kommt es nicht nach vorn: Alt+Tab, es liegt dann hinter diesem Fenster)" "  (not in front? Press Alt+Tab, it is then behind this window)") -ForegroundColor DarkGray
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = (Get-Msg "Wohin soll EVE Canary installiert werden? Canary legt dort einen Unterordner 'EVE-Canary' an. Abbrechen nimmt den Standardordner." "Where should EVE Canary be installed? Canary creates a subfolder 'EVE-Canary' there. Cancel uses the default folder.")
        $dlg.SelectedPath = $env:LOCALAPPDATA
        $dlg.ShowNewFolderButton = $true
        # Der Besitzer muss WIRKLICH angezeigt werden, sonst hat er kein
        # Fensterhandle, und dann bringt TopMost gar nichts: die Ordner-Auswahl
        # oeffnet sich hinter der Konsole und sieht aus, als kaeme sie nie.
        # Unsichtbar ist sie trotzdem, ueber Groesse 1x1 und Deckkraft 0.
        $owner = New-Object System.Windows.Forms.Form
        $owner.TopMost = $true
        $owner.ShowInTaskbar = $false
        $owner.FormBorderStyle = 'None'
        $owner.Opacity = 0
        $owner.Width = 1
        $owner.Height = 1
        $owner.StartPosition = 'CenterScreen'
        $owner.Show()
        $owner.Activate()
        $result = $dlg.ShowDialog($owner)
        $owner.Close()
        $owner.Dispose()
        if ($result -eq [System.Windows.Forms.DialogResult]::OK -and $dlg.SelectedPath) {
            if ((Split-Path $dlg.SelectedPath -Leaf) -ieq "EVE-Canary") {
                $Dir = $dlg.SelectedPath
            } else {
                $Dir = Join-Path $dlg.SelectedPath "EVE-Canary"
            }
        } else {
            Write-Host (Get-Msg "  Keine Auswahl getroffen, es bleibt beim Standardordner." "  Nothing chosen, using the default folder.")
            $Dir = $default
        }
    } catch {
        # Kein Fenster moeglich (z.B. Fernsitzung): Eingabe per Tastatur, sonst Standard
        try { $inp = Read-Host (Get-Msg "  Ordner [$default]" "  Folder [$default]") } catch { $inp = "" }
        if ($inp) {
            $Dir = [Environment]::ExpandEnvironmentVariables($inp.Trim().Trim('"'))
        } else {
            $Dir = $default
        }
    }
}
Write-Host (Get-Msg "  Installationsordner: $Dir" "  Install folder: $Dir")
Write-Host ""

function Find-Python {
    foreach ($cmd in "python", "py") {
        try {
            $v = & $cmd --version 2>$null
            if ("$v" -match "Python 3") { return $cmd }
        } catch {}
    }
    return $null
}

$py = Find-Python
if (-not $py) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        Write-Host (Get-Msg "  Python 3 fehlt, Installation laeuft ueber winget (einmalig) ..." "  Python 3 is missing, installing it with winget (once) ...")
        try {
            winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements | Out-Null
        } catch {}
        # neuen PATH anhaengen statt ersetzen (Session-Eintraege bleiben erhalten)
        $env:Path = $env:Path + ";" +
                    [Environment]::GetEnvironmentVariable("Path", "User") + ";" +
                    [Environment]::GetEnvironmentVariable("Path", "Machine")
        $py = Find-Python
    } else {
        Write-Host (Get-Msg "  Python 3 fehlt und winget ist nicht verfuegbar (aelteres Windows)." "  Python 3 is missing and winget is not available (older Windows).") -ForegroundColor Yellow
    }
}
if (-not $py) {
    Write-Host ""
    Write-Host (Get-Msg "  Python konnte nicht automatisch installiert werden." "  Python could not be installed automatically.") -ForegroundColor Yellow
    Write-Host (Get-Msg "  Bitte von https://www.python.org/downloads/ installieren," "  Please install it from https://www.python.org/downloads/,") -ForegroundColor Yellow
    Write-Host (Get-Msg "  beim Setup den Haken bei 'Add Python to PATH' setzen" "  tick 'Add Python to PATH' during setup") -ForegroundColor Yellow
    Write-Host (Get-Msg "  und diesen Befehl danach noch einmal ausfuehren." "  and then run this command again.") -ForegroundColor Yellow
    return
}
Write-Host (Get-Msg "  Python gefunden ($py)" "  Python found ($py)")

# Diese Liste MUSS alle Datendateien aus FILES in release.py enthalten, sonst
# startet eine frische Installation mit weniger Erkennung als eine aktualisierte.
# release.py prueft das vor jeder Veroeffentlichung und bricht sonst ab.
$files = "eve_dashboard.py", "ore_types.json", "ore_refine.json",
         "refine_items.json", "eve_map.json",
         "npc_factions.json", "site_sigs.json",
         "mining_tools.json", "mission_sigs.json", "mission_items.json",
         "mission_fingerprints.json", "market_types.json",
         "gank_groups.json", "skill_plan.json", "dscan_types.json", "guide_start.json", "README_INSTALL.md", "start_dashboard.bat", "uninstall.ps1"
# Erst vollstaendig in einen Temp-Ordner laden, dann ans Ziel verschieben.
# Bricht ein Download ab, bleibt keine halbe Installation am Zielort zurueck.
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("eve-canary-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force -Path $tmp | Out-Null
# Bevorzugt vom GitHub-Release laden: nur dort zaehlt GitHub die Downloads.
# Klappt das nicht, geht es ueber raw weiter, die Installation haengt nicht daran.
$relBase = $null
try {
    $vj = Invoke-WebRequest -Uri "$Repo/version.json" -UseBasicParsing |
          Select-Object -ExpandProperty Content | ConvertFrom-Json
    if ($vj.repo -and $vj.tag) {
        $relBase = "https://github.com/$($vj.repo)/releases/download/$($vj.tag)"
    }
} catch { }
try {
    foreach ($f in $files) {
        $dest = Join-Path $tmp $f
        $ok = $false
        if ($relBase) {
            try {
                Invoke-WebRequest -Uri "$relBase/$f" -OutFile $dest -UseBasicParsing
                $ok = $true
            } catch { }
        }
        if (-not $ok) {
            Invoke-WebRequest -Uri "$Repo/$f" -OutFile $dest -UseBasicParsing
        }
        Write-Host (Get-Msg "  geladen: $f" "  downloaded: $f")
    }
} catch {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    Write-Host ""
    Write-Host (Get-Msg "  Download fehlgeschlagen: $($_.Exception.Message)" "  Download failed: $($_.Exception.Message)") -ForegroundColor Red
    Write-Host (Get-Msg "  Es wurde nichts installiert. Bitte Internetverbindung pruefen und erneut versuchen." "  Nothing was installed. Please check your internet connection and try again.") -ForegroundColor Yellow
    return
}
# Laeuft schon eine Canary? Dann JETZT beenden, vor dem Austausch der Dateien.
#
# Ohne das schreibt der Installer zwar die neuen Dateien, aber der alte Prozess
# haelt Port 8765 und bedient weiter aus dem SPEICHER. Der neu gestartete kommt
# an den Port nicht heran und gibt auf. Fuer den Nutzer sieht es dann aus, als
# haette das Update gar nichts bewirkt. Genau so ging es nach dem Ausfall in
# 1.96.0 mehreren Leuten, die brav das Setup nochmal laufen liessen.
try {
    $alt = Get-NetTCPConnection -LocalPort 8765 -State Listen -ErrorAction Stop
    foreach ($proz in ($alt.OwningProcess | Select-Object -Unique)) {
        try {
            Stop-Process -Id $proz -Force -ErrorAction Stop
            Write-Host (Get-Msg "  laufende Canary beendet (PID $proz)" "  stopped the running Canary (PID $proz)")
        } catch { }
    }
    Start-Sleep -Seconds 2
} catch {
    # Get-NetTCPConnection gibt es nicht ueberall. Dann ueber netstat suchen.
    try {
        $zeilen = netstat -ano | Select-String ":8765\s.*LISTENING"
        foreach ($z in $zeilen) {
            $proz = ($z.ToString() -split '\s+')[-1]
            if ($proz -match '^\d+$') {
                try {
                    Stop-Process -Id ([int]$proz) -Force -ErrorAction Stop
                    Write-Host (Get-Msg "  laufende Canary beendet (PID $proz)" "  stopped the running Canary (PID $proz)")
                } catch { }
            }
        }
        Start-Sleep -Seconds 2
    } catch { }
}

New-Item -ItemType Directory -Force -Path $Dir | Out-Null
foreach ($f in $files) {
    Move-Item -Force (Join-Path $tmp $f) (Join-Path $Dir $f)
}
Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue

if (-not $NoShortcut) {
    $ws = New-Object -ComObject WScript.Shell
    foreach ($folder in "Desktop", "Programs") {
        $lnk = $ws.CreateShortcut((Join-Path $ws.SpecialFolders.Item($folder) "EVE Canary.lnk"))
        $lnk.TargetPath = Join-Path $Dir "start_dashboard.bat"
        $lnk.WorkingDirectory = $Dir
        $lnk.IconLocation = "$env:SystemRoot\System32\shell32.dll,13"
        $lnk.Save()
    }
    Write-Host (Get-Msg "  Verknuepfungen angelegt: Desktop und Startmenue" "  Shortcuts created: desktop and start menu")
}

Write-Host ""
Write-Host (Get-Msg "  Fertig! Canary liegt jetzt in $Dir" "  Done! Canary is now in $Dir") -ForegroundColor Green
if (-not $NoStart) {
    Write-Host (Get-Msg "  Das Dashboard startet, der Browser oeffnet sich gleich ..." "  The dashboard is starting, the browser opens in a moment ...")
    Write-Host (Get-Msg "  Das schwarze Fenster offen lassen (minimieren geht). Schliessen beendet Canary." "  Keep the black window open (you can minimize it). Closing it stops Canary.")
    Start-Process -FilePath (Join-Path $Dir "start_dashboard.bat") -WorkingDirectory $Dir
}
