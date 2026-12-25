$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Cek { if ($LASTEXITCODE -ne 0) { throw 'Berhenti: perintah di atas gagal.' } }
function Ubah($file, $cari, $ganti) {
  $path = Join-Path $PSScriptRoot $file
  $isi = [IO.File]::ReadAllText($path)
  [IO.File]::WriteAllText($path, ($isi -replace $cari, $ganti))
}

flutter create --platforms android --project-name celengan_target . ; Cek

$tes = 'test\widget_test.dart'
if ((Test-Path $tes) -and (Select-String -Path $tes -Pattern 'MyApp' -Quiet)) { Remove-Item $tes }

Ubah 'pubspec.yaml' '(?m)^version:[^\r\n]*' 'version: 2.0.0+2'
if (-not (Select-String -Path pubspec.yaml -Pattern '^\s*- assets/images/' -Quiet)) {
  Ubah 'pubspec.yaml' '(?m)^  uses-material-design: true' "  uses-material-design: true`n  assets:`n    - assets/images/"
}
Ubah 'android\app\src\main\AndroidManifest.xml' 'android:label="[^"]*"' 'android:label="Celengan Target"'

flutter pub add shared_preferences ; Cek
if (Select-String -Path pubspec.yaml -Pattern 'flutter_launcher_icons:' -Quiet) {
  flutter pub remove flutter_launcher_icons ; Cek
}

Add-Type -AssemblyName System.Drawing
$logo = [System.Drawing.Image]::FromFile((Join-Path $PSScriptRoot 'assets\icons\icon_512.png'))
$ukuran = @{ mdpi = 48; hdpi = 72; xhdpi = 96; xxhdpi = 144; xxxhdpi = 192 }
foreach ($u in $ukuran.GetEnumerator()) {
  $ikon = New-Object System.Drawing.Bitmap($logo, $u.Value, $u.Value)
  $ikon.Save((Join-Path $PSScriptRoot "android\app\src\main\res\mipmap-$($u.Key)\ic_launcher.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  $ikon.Dispose()
}
$logo.Dispose()
flutter analyze --no-fatal-infos --no-fatal-warnings ; Cek
flutter build apk --release ; Cek
Write-Host 'APK: build\app\outputs\flutter-apk\app-release.apk' -ForegroundColor Green
