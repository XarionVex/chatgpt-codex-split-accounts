<#
.SYNOPSIS
  Install the codex-account-profiles skill into ~/.claude/skills.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$source = Join-Path $repoRoot 'skills\codex-account-profiles'
$destRoot = Join-Path $env:USERPROFILE '.claude\skills'
$dest = Join-Path $destRoot 'codex-account-profiles'

if (-not (Test-Path (Join-Path $source 'SKILL.md'))) {
  throw "Skill source not found: $source\SKILL.md"
}

New-Item -ItemType Directory -Path $dest -Force | Out-Null
Copy-Item -Path (Join-Path $source '*') -Destination $dest -Recurse -Force
Write-Host "Installed skill to: $dest"
Write-Host 'Restart Claude Code (or start a new session) so the skill is picked up.'
