$ErrorActionPreference = "Stop"

$RootDir = Split-Path -Parent $PSScriptRoot
Set-Location $RootDir

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Error "Flutter SDK not found on PATH. Install Flutter: https://docs.flutter.dev/get-started/install"
}

flutter pub get

if ((Test-Path "config/dart_defines.json") -eq $false -and (Test-Path "config/dart_defines.example.json")) {
  Copy-Item "config/dart_defines.example.json" "config/dart_defines.json"
  Write-Host "Created config/dart_defines.json (git-ignored). Add GOOGLE_PLACES_API_KEY there if needed."
}

$runArgs = @("run")
if (Test-Path "config/dart_defines.json") {
  $runArgs += "--dart-define-from-file=config/dart_defines.json"
} elseif ($env:GOOGLE_PLACES_API_KEY) {
  $runArgs += "--dart-define=GOOGLE_PLACES_API_KEY=$env:GOOGLE_PLACES_API_KEY"
}
if ($args.Count -gt 0) {
  $runArgs += $args
}

& flutter @runArgs
