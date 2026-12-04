<#
.SYNOPSIS
    Google Play için imzalı Android Release AAB üretir.
.DESCRIPTION
    Ortam değişkenlerini ve Godot çalıştırıcısını denetler, AAB derlemesini
    başlatır ve build/mahallo-release.aab konumuna yazar.
#>

$ErrorActionPreference = "Stop"

# Betik hangi klasörden çalıştırılırsa çalıştırılsın depo kökünde çalış.
Set-Location (Split-Path $PSScriptRoot -Parent)

# 1. Ortam değişkenlerini denetle. Tanımlı değillerse depo dışındaki varsayılan
#    anahtar klasörü kullanılır ($HOME\mahallo-keys\: keystore + parola dosyası).
$KeyDir = Join-Path $HOME "mahallo-keys"
if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH -and (Test-Path "$KeyDir\mahallo-upload.keystore")) {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$KeyDir\mahallo-upload.keystore"
}
if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER) {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "mahallo"
}
if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD -and (Test-Path "$KeyDir\mahallo-upload.password.txt")) {
    $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = (Get-Content -Raw "$KeyDir\mahallo-upload.password.txt").Trim()
}

if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH -or -not (Test-Path $env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH)) {
    Write-Error "GODOT_ANDROID_KEYSTORE_RELEASE_PATH ayarlı değil ya da dosya bulunamadı!`nLütfen önce tools/make_keystore.ps1 ile anahtar üretip yolunu tanımlayın."
    exit 1
}

if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_USER) {
    Write-Error "GODOT_ANDROID_KEYSTORE_RELEASE_USER ayarlı değil! (Varsayılan: mahallo)"
    exit 1
}

if (-not $env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD) {
    Write-Error "GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD ayarlı değil!"
    exit 1
}

# 2. Godot'yu bul
$Godot = Get-Command "godot" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $Godot) {
    $Local = $env:LOCALAPPDATA
    $Found = Get-ChildItem "$Local\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*\Godot_v4*_console.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($Found) {
        $Godot = $Found.FullName
    }
}

if (-not $Godot) {
    Write-Error "Godot çalıştırıcısı bulunamadı."
    exit 1
}

Write-Host "Godot bulundu: $Godot" -ForegroundColor Cyan

# 3. build/ klasörünü hazırla
if (-not (Test-Path "build")) {
    New-Item -ItemType Directory -Path "build" | Out-Null
}

Write-Host "Android Release AAB derleniyor (Google Play paketi)..." -ForegroundColor Yellow

& $Godot --headless --path game --export-release "Android Release"

if ($LASTEXITCODE -eq 0 -and (Test-Path "build/mahallo-release.aab")) {
    $Size = (Get-Item "build/mahallo-release.aab").Length / 1MB
    Write-Host "`nAAB derlemesi başarıyla tamamlandı!" -ForegroundColor Green
    Write-Host "Paket: build/mahallo-release.aab ($([Math]::Round($Size, 2)) MB)" -ForegroundColor Cyan
    Write-Host "Google Play Console Dahili Test kanalına yüklemeye hazırdır." -ForegroundColor Green
} else {
    Write-Error "AAB derlemesi başarısız oldu."
}
