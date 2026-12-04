<#
.SYNOPSIS
    Google Play yükleme anahtarı (keystore) üretir.
.DESCRIPTION
    Mahallo için Android Release derlemelerinde kullanılacak 2048-bit RSA imzalama
    anahtarını üretir. Varsayılan konum depo dışıdır (kullanıcı klasöründe
    mahallo-keys\); anahtarın ve parolanın bir yedeğini ayrıca güvenli bir yerde saklayın.
    Kaybolursa Play Console'dan yükleme anahtarı sıfırlaması istemek gerekir.
#>

param (
    [string]$KeystorePath = (Join-Path $HOME "mahallo-keys\mahallo-upload.keystore"),
    [string]$Alias = "mahallo",
    [int]$ValidityDays = 10000
)

# 1. keytool.exe konumunu bul
$Keytool = Get-Command "keytool" -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $Keytool) {
    $Candidates = @(
        "C:\Program Files\Android\openjdk\*\bin\keytool.exe",
        "C:\Program Files\Java\*\bin\keytool.exe",
        "$env:JAVA_HOME\bin\keytool.exe",
        "$env:LOCALAPPDATA\Android\*\bin\keytool.exe"
    )
    foreach ($Pattern in $Candidates) {
        $Found = Get-Item $Pattern -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($Found) {
            $Keytool = $Found.FullName
            break
        }
    }
}

if (-not $Keytool) {
    Write-Error "keytool.exe bulunamadı. Lütfen JDK veya Android Studio kurulu olduğundan emin olun."
    exit 1
}

Write-Host "keytool bulundu: $Keytool" -ForegroundColor Cyan

if (Test-Path $KeystorePath) {
    Write-Warning "Keystore dosyası zaten mevcut: $KeystorePath"
    Write-Host "Yeni bir anahtar üretilmedi. Var olan anahtarı kullanabilirsiniz."
    exit 0
}

New-Item -ItemType Directory -Force -Path (Split-Path $KeystorePath -Parent) | Out-Null

Write-Host "Google Play yükleme anahtarı üretiliyor: $KeystorePath (Alias: $Alias)..." -ForegroundColor Yellow
Write-Host "Parola belirlemeniz istenecektir. Belirlediğiniz parolayı lütfen güvenli bir yerde saklayın!`n" -ForegroundColor Green

& $Keytool -genkey -v `
    -keystore $KeystorePath `
    -alias $Alias `
    -keyalg RSA `
    -keysize 2048 `
    -validity $ValidityDays

if ($LASTEXITCODE -eq 0 -and (Test-Path $KeystorePath)) {
    Write-Host "`nKeystore başarıyla oluşturuldu: $KeystorePath" -ForegroundColor Green
    Write-Host "Release AAB derlemek için aşağıdaki ortam değişkenlerini kullanabilirsiniz:" -ForegroundColor Cyan
    Write-Host "`$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = `"$((Resolve-Path $KeystorePath).Path)`""
    Write-Host "`$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = `"$Alias`""
    Write-Host "`$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = `"<belirlediginiz_parola>`""
} else {
    Write-Error "Keystore oluşturulurken bir hata oluştu."
}
