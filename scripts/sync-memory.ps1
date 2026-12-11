<#
.SYNOPSIS
  Sync the shared memory vault between the repo copy and the local canonical copy.

.DESCRIPTION
  Canonical local vault : %USERPROFILE%\.codex-profiles\shared\memory.md
                          (override with $env:CODEX_SHARED_MEMORY, or
                           $env:CODEX_PROFILES_ROOT\shared\memory.md)
  Repo copy             : <repo>\shared-memory\MEMORY.md

  ChatGPT/Codex server memory is per-account and cannot be merged. This vault
  is the local bridge: Codex profiles read it via AGENTS.md, and you carry
  facts between the two accounts by running this script after edits.

  Never put tokens, passwords, or auth.json contents in the vault.

.PARAMETER Direction
  repo-to-local (default) : repo copy -> canonical (first run / restore)
  local-to-repo           : canonical -> repo copy (after Codex sessions add facts)
  auto                    : copy whichever file is newer

.EXAMPLE
  .\scripts\sync-memory.ps1
  .\scripts\sync-memory.ps1 local-to-repo
  .\scripts\sync-memory.ps1 auto
#>
[CmdletBinding()]
param(
  [Parameter(Position = 0)]
  [ValidateSet('repo-to-local', 'local-to-repo', 'auto')]
  [string]$Direction = 'repo-to-local'
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$repoFile = Join-Path $repoRoot 'shared-memory\MEMORY.md'

$localFile = if ($env:CODEX_SHARED_MEMORY) {
  $env:CODEX_SHARED_MEMORY
} elseif ($env:CODEX_PROFILES_ROOT) {
  Join-Path $env:CODEX_PROFILES_ROOT 'shared\memory.md'
} else {
  Join-Path $env:USERPROFILE '.codex-profiles\shared\memory.md'
}

foreach ($required in @($repoFile)) {
  if (-not (Test-Path $required)) { throw "Missing vault file: $required" }
}

$localDir = Split-Path -Parent $localFile
New-Item -ItemType Directory -Path $localDir -Force | Out-Null

function Copy-Vault([string]$From, [string]$To) {
  Copy-Item -Path $From -Destination $To -Force
  Write-Host "Synced: $From -> $To"
}

switch ($Direction) {
  'repo-to-local' {
    Copy-Vault $repoFile $localFile
  }
  'local-to-repo' {
    if (-not (Test-Path $localFile)) {
      Copy-Vault $repoFile $localFile
      Write-Host 'No local vault yet — seeded it from the repo copy.'
    } else {
      Copy-Vault $localFile $repoFile
    }
  }
  'auto' {
    if (-not (Test-Path $localFile)) {
      Copy-Vault $repoFile $localFile
    } elseif ((Get-Item $localFile).LastWriteTimeUtc -gt (Get-Item $repoFile).LastWriteTimeUtc) {
      Copy-Vault $localFile $repoFile
    } else {
      Copy-Vault $repoFile $localFile
    }
  }
}

Write-Host "Canonical vault: $localFile"
Write-Host 'Tip: after Codex adds facts locally, run: .\scripts\sync-memory.ps1 local-to-repo  then commit the repo copy.'
