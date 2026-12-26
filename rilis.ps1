param([Parameter(Mandatory)][string]$Catatan)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$repo = 'irwansyah2728/celengan-target'

$v = Select-String -Path pubspec.yaml -Pattern '^version:\s*([\d.]+)\+(\d+)'
if (-not $v) { throw 'Baris version di pubspec.yaml tidak terbaca.' }
$versi = $v.Matches[0].Groups[1].Value
$kode = [int]$v.Matches[0].Groups[2].Value

flutter build apk --release
if ($LASTEXITCODE -ne 0) { throw 'Build gagal.' }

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
Write-Host "Siap. Buat release dengan tag v$versi di https://github.com/$repo/releases/new" -ForegroundColor Green
Write-Host 'Unggah dua file dari folder rilis: app-release.apk dan latest.json'
explorer rilis
