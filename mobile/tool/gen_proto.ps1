$ErrorActionPreference = "Stop"
if (Test-Path "C:\src\flutter\bin") {
  $env:PATH = "C:\src\flutter\bin;$env:PATH"
}
$pubBin = Join-Path $env:LOCALAPPDATA "Pub\Cache\bin"
if (Test-Path $pubBin) {
  $env:PATH = "$pubBin;$env:PATH"
}
$goBin = Join-Path $env:USERPROFILE "go\bin"
if (Test-Path $goBin) {
  $env:PATH = "$goBin;$env:PATH"
}

Push-Location (Join-Path $PSScriptRoot "..\..\proto")
try {
  buf generate --template ..\mobile\tool\buf.gen.dart.yaml
  Write-Output "Generated Dart protos in mobile/lib/gen"
} finally {
  Pop-Location
}
