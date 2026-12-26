$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Cek { if ($LASTEXITCODE -ne 0) { throw 'Berhenti: perintah di atas gagal.' } }
function Ubah($file, $cari, $ganti) {
  $path = Join-Path $PSScriptRoot $file
  [IO.File]::WriteAllText($path, ([IO.File]::ReadAllText($path) -replace $cari, $ganti))
}

$m = 'android\app\src\main\AndroidManifest.xml'
if (-not (Select-String -Path $m -Pattern 'REQUEST_INSTALL_PACKAGES' -Quiet)) {
  Ubah $m '<application' "<uses-permission android:name=`"android.permission.INTERNET`"/>`n    <uses-permission android:name=`"android.permission.REQUEST_INSTALL_PACKAGES`"/>`n    <application"
}
Ubah 'pubspec.yaml' '(?m)^version:[^\r\n]*' 'version: 2.2.0+4'
if (-not (Select-String -Path .gitignore -Pattern '^rilis/' -Quiet)) {
  Add-Content .gitignore "`nrilis/`n*.keystore`n*.jks"
}
flutter pub add http package_info_plus path_provider open_filex crypto ; Cek

$key = "$env:USERPROFILE\.android\debug.keystore"
if (Test-Path $key) {
  New-Item -ItemType Directory -Force D:\dwonload\kunci-celengan | Out-Null
  Copy-Item $key D:\dwonload\kunci-celengan\debug.keystore -Force
  Write-Host 'Kunci dicadangkan ke D:\dwonload\kunci-celengan' -ForegroundColor Green
} else {
  Write-Warning "debug.keystore tidak ditemukan di $key. Kabari sebelum merilis."
}
flutter build apk --release ; Cek
