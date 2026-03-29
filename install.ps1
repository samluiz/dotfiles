param(
  [string]$AlacrittyConfigDir = (Join-Path $env:APPDATA 'alacritty'),
  [switch]$SkipOhMyPoshInstall,
  [switch]$SkipThemeRepo,
  [switch]$SkipProfileLoader
)

$ErrorActionPreference = 'Stop'

$dotfilesRoot = Join-Path $PSScriptRoot 'alacritty'
if (-not (Test-Path -LiteralPath $dotfilesRoot)) {
  throw "Dotfiles source not found: $dotfilesRoot"
}

Write-Host "Applying Alacritty + PowerShell dotfiles to: $AlacrittyConfigDir" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $AlacrittyConfigDir | Out-Null

$copyItems = @(
  'alacritty.toml',
  'omp-agentic.omp.json',
  'agentic-pwsh-profile.ps1'
)

foreach ($item in $copyItems) {
  Copy-Item -LiteralPath (Join-Path $dotfilesRoot $item) -Destination (Join-Path $AlacrittyConfigDir $item) -Force
}

New-Item -ItemType Directory -Force -Path (Join-Path $AlacrittyConfigDir 'scripts') | Out-Null
Copy-Item -LiteralPath (Join-Path $dotfilesRoot 'scripts\*') -Destination (Join-Path $AlacrittyConfigDir 'scripts') -Recurse -Force

New-Item -ItemType Directory -Force -Path (Join-Path $AlacrittyConfigDir 'themes') | Out-Null
Copy-Item -LiteralPath (Join-Path $dotfilesRoot 'themes\current.toml') -Destination (Join-Path $AlacrittyConfigDir 'themes\current.toml') -Force

if (-not $SkipOhMyPoshInstall) {
  if (-not (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
    if (Get-Command winget -ErrorAction SilentlyContinue) {
      Write-Host 'Installing Oh My Posh via winget...' -ForegroundColor Yellow
      winget install --id JanDeDobbeleer.OhMyPosh -e --accept-package-agreements --accept-source-agreements
    }
    else {
      Write-Warning 'winget not found. Install Oh My Posh manually: winget install JanDeDobbeleer.OhMyPosh'
    }
  }
}

if (-not $SkipThemeRepo) {
  $themeRepo = Join-Path $AlacrittyConfigDir 'themes\alacritty-theme'
  if (-not (Test-Path -LiteralPath $themeRepo)) {
    Write-Host 'Cloning alacritty-theme repository...' -ForegroundColor Yellow
    git clone https://github.com/alacritty/alacritty-theme.git $themeRepo
  }
  else {
    Write-Host 'Updating alacritty-theme repository...' -ForegroundColor Yellow
    git -C $themeRepo pull --ff-only
  }
}

if (-not $SkipProfileLoader) {
  $loaderLine = ". '$AlacrittyConfigDir\\agentic-pwsh-profile.ps1'"
  $profilePaths = @(
    (Join-Path $HOME 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'),
    (Join-Path $HOME 'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
  )

  foreach ($profilePath in $profilePaths) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $profilePath) | Out-Null
    if (-not (Test-Path -LiteralPath $profilePath)) {
      New-Item -ItemType File -Path $profilePath | Out-Null
    }

    $content = Get-Content -Raw -LiteralPath $profilePath
    if ($content -notmatch [regex]::Escape($loaderLine)) {
      Add-Content -LiteralPath $profilePath -Value "`r`n$loaderLine`r`n"
    }
  }
}

Write-Host ''
Write-Host 'Done.' -ForegroundColor Green
Write-Host 'Open a new Alacritty window to load the new shell prompt + settings.' -ForegroundColor Cyan
