# ============================================================
#  ProtonVPN Auto-Reconnect Skript
#  Wechselt den VPN-Server automatisch alle X Gigabyte
#  damit Downloads (z.B. Epic Games) nicht abbrechen.
# ============================================================

# ---- EINSTELLUNGEN (hier kannst du anpassen) ---------------
$LimitGB        = 3.0          # Nach wieviel GB reconnecten (z.B. 3.0)
$CheckInterval  = 10           # Prüfintervall in Sekunden
$NetworkAdapter = "ProtonVPN"  # Teil des Adapternamens (Großschreibung egal)
# ------------------------------------------------------------

$protonPaths = @(
    "$env:LOCALAPPDATA\Programs\ProtonVPN\ProtonVPN.exe",
    "C:\Program Files\Proton\VPN\v3\ProtonVPN.exe",
    "C:\Program Files (x86)\ProtonVPN\ProtonVPN.exe",
    "C:\Program Files\ProtonVPN\ProtonVPN.exe"
)

$protonExe = $null
foreach ($p in $protonPaths) {
    if (Test-Path $p) { $protonExe = $p; break }
}

if (-not $protonExe) {
    $found = Get-Command "protonvpn-cli.exe" -ErrorAction SilentlyContinue
    if ($found) { $protonExe = $found.Source }
}

if (-not $protonExe) {
    Write-Host "FEHLER: ProtonVPN-Executable nicht gefunden." -ForegroundColor Red
    Write-Host "Bitte trage den Pfad manuell in die Variable `$protonPaths ein." -ForegroundColor Yellow
    Read-Host "Enter zum Beenden"
    exit 1
}

Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "  ProtonVPN Auto-Reconnect gestartet" -ForegroundColor Cyan
Write-Host "  Reconnect nach je $LimitGB GB Datenverbrauch" -ForegroundColor Cyan
Write-Host "  ProtonVPN: $protonExe" -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

function Get-VpnBytes {
    $adapters = Get-NetAdapterStatistics | Where-Object { $_.Name -ilike "*$NetworkAdapter*" }
    if (-not $adapters) { return 0 }
    $total = 0
    foreach ($a in $adapters) { $total += $a.ReceivedBytes + $a.SentBytes }
    return $total
}

function Reconnect-VPN {
    Write-Host ""
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Limit erreicht – reconnecte VPN..." -ForegroundColor Yellow

    $cliPath = "$env:LOCALAPPDATA\Programs\ProtonVPN\protonvpn-cli.exe"
    if (Test-Path $cliPath) {
        & $cliPath disconnect | Out-Null
        Start-Sleep -Seconds 3
        & $cliPath connect --fastest | Out-Null
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] VPN reconnected (CLI)." -ForegroundColor Green
    } else {
        Write-Host "  -> Nutze GUI-Methode (App neu starten)..." -ForegroundColor Gray
        Stop-Process -Name "ProtonVPN" -Force -ErrorAction SilentlyContinue
        Start-Sleep -Seconds 3
        Start-Process $protonExe
        Start-Sleep -Seconds 8
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] ProtonVPN neu gestartet." -ForegroundColor Green
        Write-Host "  HINWEIS: Auto-Connect in ProtonVPN-Einstellungen aktivieren!" -ForegroundColor Yellow
    }
    Write-Host ""
}

$LimitBytes    = [long]($LimitGB * 1GB)
$lastBytes     = Get-VpnBytes
$sessionBytes  = 0
$reconnectCount = 0

Write-Host "Starte Überwachung... (Strg+C zum Beenden)" -ForegroundColor Gray
Write-Host ""

while ($true) {
    Start-Sleep -Seconds $CheckInterval

    $currentBytes = Get-VpnBytes
    $delta        = $currentBytes - $lastBytes
    if ($delta -lt 0) { $delta = 0 }

    $sessionBytes += $delta
    $lastBytes     = $currentBytes

    $sessionGB = [math]::Round($sessionBytes / 1GB, 2)
    $remaining = [math]::Round(($LimitBytes - $sessionBytes) / 1MB, 0)

    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Verbrauch diese Session: $sessionGB GB  |  Noch ~$remaining MB bis Reconnect" -ForegroundColor White

    if ($sessionBytes -ge $LimitBytes) {
        $reconnectCount++
        Write-Host "  (Reconnect #$reconnectCount)" -ForegroundColor Magenta
        Reconnect-VPN
        Start-Sleep -Seconds 5
        $lastBytes    = Get-VpnBytes
        $sessionBytes = 0
    }
}
