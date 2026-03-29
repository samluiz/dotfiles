# Agentic coding shell defaults
$env:EDITOR = 'code'
$env:VISUAL = 'code'

$isInteractive = [Environment]::UserInteractive
$supportsVT = $false
try {
  $supportsVT = $Host.UI.SupportsVirtualTerminal
}
catch {
  $supportsVT = $false
}

$ompConfig = 'C:\Users\samue\AppData\Roaming\alacritty\omp-agentic.omp.json'
if ($isInteractive -and (Test-Path -LiteralPath $ompConfig) -and (Get-Command oh-my-posh -ErrorAction SilentlyContinue)) {
  try {
    oh-my-posh init pwsh --config $ompConfig | Invoke-Expression
  }
  catch {
  }
}

if ($isInteractive -and $supportsVT -and ($Host.Name -eq 'ConsoleHost') -and (Get-Module -ListAvailable -Name PSReadLine)) {
  Import-Module PSReadLine -ErrorAction SilentlyContinue

  Set-PSReadLineOption -HistoryNoDuplicates -ErrorAction SilentlyContinue
  Set-PSReadLineOption -MaximumHistoryCount 50000 -ErrorAction SilentlyContinue
  Set-PSReadLineOption -EditMode Windows -ErrorAction SilentlyContinue

  Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete -ErrorAction SilentlyContinue
  Set-PSReadLineKeyHandler -Chord 'Ctrl+d' -Function DeleteCharOrExit -ErrorAction SilentlyContinue
  Set-PSReadLineKeyHandler -Chord 'Ctrl+LeftArrow' -Function BackwardWord -ErrorAction SilentlyContinue
  Set-PSReadLineKeyHandler -Chord 'Ctrl+RightArrow' -Function ForwardWord -ErrorAction SilentlyContinue
}

Set-Alias -Name ll -Value Get-ChildItem -Option AllScope

function .. { Set-Location .. }
function ... { Set-Location ../.. }

# Linux-style compatibility helpers for common commands.
function which {
  param([Parameter(Mandatory = $true)][string]$Name)
  Get-Command -Name $Name -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty Source -Unique
}

function touch {
  param([Parameter(Mandatory = $true, ValueFromRemainingArguments = $true)][string[]]$Path)
  foreach ($item in $Path) {
    if (Test-Path -LiteralPath $item) {
      (Get-Item -LiteralPath $item).LastWriteTime = Get-Date
    }
    else {
      New-Item -ItemType File -Path $item -Force | Out-Null
    }
  }
}

function head {
  param(
    [int]$n = 10,
    [Parameter(Mandatory = $true)][string]$Path
  )
  Get-Content -Path $Path -Head $n
}

function tail {
  param(
    [int]$n = 10,
    [Parameter(Mandatory = $true)][string]$Path
  )
  Get-Content -Path $Path -Tail $n
}

function grep {
  param(
    [Parameter(Mandatory = $true, Position = 0)][string]$Pattern,
    [Parameter(Position = 1, ValueFromRemainingArguments = $true)][string[]]$Path
  )

  if (Get-Command rg -ErrorAction SilentlyContinue) {
    if ($Path -and $Path.Count -gt 0) {
      rg --line-number --color never -- $Pattern @Path
    }
    else {
      rg --line-number --color never -- $Pattern .
    }
    return
  }

  if ($Path -and $Path.Count -gt 0) {
    Select-String -Pattern $Pattern -Path $Path
  }
  else {
    Select-String -Pattern $Pattern -Path * -Recurse
  }
}

function mkdir {
  param(
    [Alias('p')][switch]$Parents,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Path
  )

  if (-not $Path -or $Path.Count -eq 0) {
    Write-Error "mkdir: missing operand"
    return
  }

  foreach ($target in $Path) {
    if ($target) {
      New-Item -ItemType Directory -Path $target -Force:$Parents | Out-Null
    }
  }
}

function export {
  param([Parameter(Mandatory = $true)][string]$Assignment)

  if ($Assignment -match '^([^=]+)=(.*)$') {
    $name = $matches[1]
    $value = $matches[2]
    Set-Item -Path ("Env:" + $name) -Value $value
    return
  }

  Write-Error "export: use NAME=VALUE format"
}
