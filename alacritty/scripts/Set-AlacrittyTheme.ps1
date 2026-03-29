param(
  [Parameter(Mandatory = $true)]
  [string]$Theme
)

$root = Split-Path -Parent $PSScriptRoot
$themeDir = Join-Path $root 'themes\alacritty-theme\themes'
$target = Join-Path $root 'themes\current.toml'

if (-not (Test-Path -LiteralPath $themeDir)) {
  Write-Error "Theme directory not found: $themeDir"
  exit 1
}

$requested = if ($Theme.EndsWith('.toml')) { $Theme } else { "$Theme.toml" }
$source = Join-Path $themeDir $requested

if (-not (Test-Path -LiteralPath $source)) {
  $matches = Get-ChildItem -LiteralPath $themeDir -Filter '*.toml' |
    Where-Object { $_.BaseName -like "*$Theme*" } |
    Sort-Object Name

  Write-Error "Theme '$Theme' not found."

  if ($matches) {
    Write-Host "Closest matches:" -ForegroundColor Yellow
    $matches | ForEach-Object { Write-Host (" - " + $_.BaseName) }
  }

  exit 1
}

Copy-Item -LiteralPath $source -Destination $target -Force
Write-Host "Applied theme: $((Get-Item -LiteralPath $source).BaseName)" -ForegroundColor Green
Write-Host "Restart Alacritty or open a new window to see the theme." -ForegroundColor Cyan