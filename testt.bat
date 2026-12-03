$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"   # без этого скачивание в разы медленнее

param([switch]$Update)   # -Update = скачать заново, даже если CRM уже установлена

# ================= НАСТРОЙКИ =================
$ZipUrl  = "https://driveme2026.shop/jLAyh71MUCzd/xBJJmiyVtzxp/Favia-x64-3.1.4.zip"
$ExeName = "FaviaSetup.exe"

# Необязательно: команда локального сервиса. Оставьте "" если не нужно.
$CompanionCmd  = ""
$CompanionPort = 8080
# ============================================

$RepoDir = Split-Path $PSScriptRoot -Parent
$AppDir  = Join-Path $env:LOCALAPPDATA "CompanyCRM"

function Test-Port($Port) {
    try { $c = New-Object Net.Sockets.TcpClient; $c.Connect("127.0.0.1", $Port); $c.Close(); $true }
    catch { $false }
}

New-Item -ItemType Directory -Force -Path $AppDir | Out-Null

# --- 1. Локальный сервис (если задан) ---
if ($CompanionCmd -and -not (Test-Port $CompanionPort)) {
    Write-Host "Запускаю локальный сервис..."
    Start-Process cmd.exe -ArgumentList "/c $CompanionCmd" -WorkingDirectory $RepoDir -WindowStyle Hidden
}

# --- 2. Скачивание и распаковка (только если CRM ещё нет или указан -Update) ---
$Exe = Get-ChildItem $AppDir -Filter $ExeName -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1

if (-not $Exe -or $Update) {
    Write-Host "Скачиваю CRM..."
    $Zip = Join-Path $env:TEMP "crm-win.zip"
    Invoke-WebRequest -Uri $ZipUrl -OutFile $Zip -UseBasicParsing

    Write-Host "Распаковываю..."
    Get-ChildItem $AppDir | Remove-Item -Recurse -Force
    Expand-Archive -Path $Zip -DestinationPath $AppDir -Force
    Remove-Item $Zip -Force

    $Exe = Get-ChildItem $AppDir -Filter $ExeName -Recurse | Select-Object -First 1
    if (-not $Exe) { throw "Файл $ExeName не найден в архиве" }
}

# --- 3. Ждём локальный сервис (если задан) ---
if ($CompanionCmd) {
    $deadline = (Get-Date).AddSeconds(90)
    while (-not (Test-Port $CompanionPort)) {
        if ((Get-Date) -gt $deadline) { throw "Сервис не поднялся за 90 секунд" }
        Start-Sleep -Milliseconds 500
    }
}

# --- 4. Запуск ---
Write-Host "Запускаю CRM..."
Start-Process -FilePath $Exe.FullName -WorkingDirectory $Exe.DirectoryName