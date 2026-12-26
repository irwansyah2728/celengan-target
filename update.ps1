param([string]$Catatan = 'Perbaikan dan pembaruan')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$repo = 'irwansyah2728/celengan-target'
function Cek { if ($LASTEXITCODE -ne 0) { throw 'Berhenti: perintah di atas gagal.' } }

gh auth status ; Cek

# 1. Pasang patch terbaru dari D:\dwonload (kalau ada)
$patch = Get-ChildItem 'D:\dwonload\celengan-patch*.zip' -ErrorAction SilentlyContinue |
  Sort-Object LastWriteTime | Select-Object -Last 1
if ($patch) {
  Write-Host "Memasang $($patch.Name)" -ForegroundColor Cyan
  Expand-Archive $patch.FullName -DestinationPath $PSScriptRoot -Force
  if (Test-Path .\pasang.ps1) {
    powershell -ExecutionPolicy Bypass -File .\pasang.ps1 ; Cek
    Remove-Item .\pasang.ps1
  }
} else {
  Write-Host 'Tidak ada patch baru, merilis kode yang sekarang.' -ForegroundColor Yellow
}

# 2. Naikkan versi otomatis
$file = Join-Path $PSScriptRoot 'pubspec.yaml'
$asli = [IO.File]::ReadAllText($file)
if ($asli -notmatch '(?m)^version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)') { throw 'Versi tidak terbaca.' }
$versi = "$($Matches[1]).$($Matches[2]).$([int]$Matches[3] + 1)"
$kode = [int]$Matches[4] + 1
[IO.File]::WriteAllText($file, ($asli -replace '(?m)^version:[^\r\n]*', "version: $versi+$kode"))

# 3. Build
flutter build apk --release
if ($LASTEXITCODE -ne 0) {
  [IO.File]::WriteAllText($file, $asli)
  throw 'Build gagal. Versi dikembalikan.'
}

New-Item -ItemType Directory -Force rilis | Out-Null
Copy-Item build\app\outputs\flutter-apk\app-release.apk rilis\app-release.apk -Force
$apk = Get-Item rilis\app-release.apk
$json = [ordered]@{
  version     = $versi
  versionCode = $kode
  apkUrl      = "https://github.com/$repo/releases/download/v$versi/app-release.apk"
  changelog   = $Catatan
  mandatory   = $false
  fileSize    = $apk.Length
  sha256      = (Get-FileHash $apk.FullName -Algorithm SHA256).Hash.ToLower()
} | ConvertTo-Json
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'rilis\latest.json'), $json)

# 4. Simpan kode dan terbitkan rilis
git add -A ; Cek
git commit -m "v$versi $Catatan" ; Cek
git push ; Cek
gh release create "v$versi" rilis\app-release.apk rilis\latest.json --repo $repo --title "v$versi" --notes "$Catatan" --latest ; Cek

if ($patch) {
  New-Item -ItemType Directory -Force D:\dwonload\terpasang | Out-Null
  Move-Item $patch.FullName D:\dwonload\terpasang\ -Force
}
Write-Host "Selesai. v$versi sudah terbit, buka aplikasi di HP." -ForegroundColor Green
