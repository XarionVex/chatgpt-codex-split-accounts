<#
.SYNOPSIS
  Manage per-account Codex CLI profiles via CODEX_HOME.

.DESCRIPTION
  The Codex CLI stores its login under $CODEX_HOME (default ~/.codex).
  Pointing CODEX_HOME at a profile folder gives that Codex instance its own
  independent login, without touching the unified ChatGPT/Codex desktop app
  or the default ~/.codex profile.

  Profiles live under $CODEX_PROFILES_ROOT (default %USERPROFILE%\.codex-profiles).

  This script never reads, prints, copies, or backs up auth tokens. `list`
  only reports whether an auth.json file exists in each profile folder.

.EXAMPLE
  .\scripts\codex-profile.ps1 add primary
  .\scripts\codex-profile.ps1 login primary
  .\scripts\codex-profile.ps1 run secondary exec "fix the tests"
  .\scripts\codex-profile.ps1 list
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0, Mandatory = $true)]
  [ValidateSet('add', 'list', 'login', 'run')]
  [string]$Command,

  [Parameter(Position = 1)]
  [string]$Name,

  [Parameter(Position = 2, ValueFromRemainingArguments = $true)]
  [string[]]$CodexArgs
)

$ErrorActionPreference = 'Stop'

$Root = if ($env:CODEX_PROFILES_ROOT) {
  $env:CODEX_PROFILES_ROOT
} else {
  Join-Path $env:USERPROFILE '.codex-profiles'
}

function ConvertTo-SafeName([string]$ProfileName) {
  if ([string]::IsNullOrWhiteSpace($ProfileName)) {
    throw 'A profile name is required (letters, digits, dash, underscore).'
  }
  if ($ProfileName -notmatch '^[A-Za-z0-9][A-Za-z0-9_-]*$') {
    throw "Invalid profile name '$ProfileName'. Use letters, digits, dash, underscore."
  }
  return $ProfileName
}

function Get-ProfilePath([string]$ProfileName) {
  return (Join-Path $Root (ConvertTo-SafeName $ProfileName))
}

function Assert-Codex {
  if (-not (Get-Command codex -ErrorAction SilentlyContinue)) {
    throw 'The `codex` CLI was not found on PATH. Install it first (e.g. `npm i -g @openai/codex`) and retry.'
  }
}

function Invoke-WithProfile([string]$ProfilePath, [string[]]$ArgsToPass) {
  $previous = $env:CODEX_HOME
  try {
    $env:CODEX_HOME = $ProfilePath
    Assert-Codex
    & codex @ArgsToPass
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  } finally {
    if ($null -eq $previous) { Remove-Item Env:CODEX_HOME -ErrorAction SilentlyContinue }
    else { $env:CODEX_HOME = $previous }
  }
}

switch ($Command) {
  'add' {
    $path = Get-ProfilePath $Name
    if (Test-Path $path) {
      Write-Host "Profile '$Name' already exists: $path"
    } else {
      New-Item -ItemType Directory -Path $path -Force | Out-Null
      Write-Host "Created profile '$Name': $path"
    }
    Write-Host "Next: .\scripts\codex-profile.ps1 login $Name   (sign in as that account)"
  }

  'list' {
    if (-not (Test-Path $Root)) {
      Write-Host "No profiles yet. '$Root' does not exist."
      Write-Host "Create one: .\scripts\codex-profile.ps1 add primary"
      break
    }
    $profiles = Get-ChildItem -Path $Root -Directory
    if (-not $profiles) {
      Write-Host "No profiles found under $Root."
      break
    }
    foreach ($p in $profiles) {
      $authState = if (Test-Path (Join-Path $p.FullName 'auth.json')) {
        'logged in (auth file present)'
      } else {
        'not logged in'
      }
      Write-Host ("{0,-20} {1}" -f $p.Name, $authState)
    }
  }

  'login' {
    $path = Get-ProfilePath $Name
    if (-not (Test-Path $path)) {
      throw "Profile '$Name' does not exist. Create it first: .\scripts\codex-profile.ps1 add $Name"
    }
    Write-Host "Starting 'codex login' for profile '$Name' ($path)."
    Write-Host 'Complete the sign-in in your browser as the account meant for this profile.'
    Invoke-WithProfile $path @('login')
  }

  'run' {
    $path = Get-ProfilePath $Name
    if (-not (Test-Path $path)) {
      throw "Profile '$Name' does not exist. Create it first: .\scripts\codex-profile.ps1 add $Name"
    }
    if (-not (Test-Path (Join-Path $path 'auth.json'))) {
      throw "Profile '$Name' has no login yet. Run: .\scripts\codex-profile.ps1 login $Name"
    }
    Invoke-WithProfile $path $CodexArgs
  }
}
