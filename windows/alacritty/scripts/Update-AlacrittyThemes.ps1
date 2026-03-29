$root = Split-Path -Parent $PSScriptRoot
$repoDir = Join-Path $root 'themes\alacritty-theme'

if (-not (Test-Path -LiteralPath $repoDir)) {
  Write-Error "Theme repository not found at: $repoDir"
  Write-Host "Run: git clone https://github.com/alacritty/alacritty-theme.git themes/alacritty-theme"
  exit 1
}

Push-Location $repoDir
try {
  git pull --ff-only
}
finally {
  Pop-Location
}