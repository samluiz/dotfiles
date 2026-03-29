param(
  [switch]$Simple
)

$root = Split-Path -Parent $PSScriptRoot
$themeDir = Join-Path $root 'themes\alacritty-theme\themes'

if (-not (Test-Path -LiteralPath $themeDir)) {
  Write-Error "Theme directory not found: $themeDir"
  exit 1
}

$themes = Get-ChildItem -LiteralPath $themeDir -Filter '*.toml' | Sort-Object Name

if ($Simple) {
  $themes | ForEach-Object { $_.BaseName }
  exit 0
}

Write-Host "Available Alacritty themes:" -ForegroundColor Cyan
$themes | ForEach-Object { Write-Host (" - " + $_.BaseName) }