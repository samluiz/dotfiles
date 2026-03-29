# Windows Dotfiles: Alacritty + PowerShell + Oh My Posh

This folder contains a reproducible setup for:
- Alacritty config
- Oh My Posh prompt theme
- PowerShell profile customizations
- Alacritty theme management scripts

## One-shot install
Run from this `dotfiles` directory:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

## What install.ps1 does
- Copies all config files to `%APPDATA%\alacritty`
- Installs Oh My Posh (if missing) using `winget`
- Clones/updates `alacritty-theme` in `%APPDATA%\alacritty\themes\alacritty-theme`
- Adds profile loader line to both:
  - `~/Documents/PowerShell/Microsoft.PowerShell_profile.ps1`
  - `~/Documents/WindowsPowerShell/Microsoft.PowerShell_profile.ps1`

## Optional flags
- Skip profile loader edits:
  `powershell -ExecutionPolicy Bypass -File .\install.ps1 -SkipProfileLoader`
- Skip Oh My Posh install:
  `powershell -ExecutionPolicy Bypass -File .\install.ps1 -SkipOhMyPoshInstall`
- Skip theme repo clone/update:
  `powershell -ExecutionPolicy Bypass -File .\install.ps1 -SkipThemeRepo`
- Custom Alacritty target path:
  `powershell -ExecutionPolicy Bypass -File .\install.ps1 -AlacrittyConfigDir C:\path\to\alacritty`

## Included files
- `alacritty/alacritty.toml`
- `alacritty/omp-agentic.omp.json`
- `alacritty/agentic-pwsh-profile.ps1`
- `alacritty/themes/current.toml`
- `alacritty/scripts/*.ps1`

