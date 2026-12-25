# Builds the Windows app and its installer (build\windows\Talqin-Setup-<version>.exe). On Windows, with Flutter, Visual
# Studio's C++ build tools and Inno Setup 6:
#   powershell -ExecutionPolicy Bypass -File tool\windows\build.ps1 [-Defines storage.json,desk.json]
# Defines: files for --dart-define-from-file (Talqin's own builds; without them the app works, signing in does not).
param([string[]]$Defines = @(), [string]$Iscc = "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", [switch]$AppOnly)
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..\..')
$from = @($Defines -split ',' | Where-Object { $_ } | ForEach-Object { "--dart-define-from-file=$_" })
# assets dropped since the last build stay in Flutter's folders, and the installer takes them: a fresh start
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue build\flutter_assets, .dart_tool\flutter_build, build\windows\x64\runner\Release
flutter pub get
if ($LASTEXITCODE) { exit 1 }
flutter build windows --release @from
if ($LASTEXITCODE) { exit 1 }
if ($AppOnly) { exit 0 }
$version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([\d.]+)').Matches[0].Groups[1].Value
& $Iscc /Qp "/DVersion=$version" tool\windows\talqin.iss
if ($LASTEXITCODE) { exit 1 }
$setup = "build\windows\Talqin-Setup-$version.exe"
"$setup  $((Get-FileHash $setup).Hash.ToLower())"
