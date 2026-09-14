# Install standalone agent personas (.agent.md) into VS Code (Copilot).
# Agents are separate from workflows — the ticket-to-pr workflow references them by name
# via `refinement.persona_agent` in t2p-config.yaml, but does not ship them.
#
# Usage: .\install-agents.ps1 [-Workspace <path>] [-Only <agent-name>] [-Force]
#
#   -Workspace <path>   Install into <path>\.github\prompts instead of the user-level folder
#   -Only <name>        Install only the named agent (filename without .agent.md)
#   -Force              Overwrite an agent file even if it already exists
#
# By default, copies every agents\*.agent.md into %APPDATA%\Code\User\prompts
# (the same folder VS Code discovers .prompt.md and .agent.md files in).

param(
    [string]$Workspace,
    [string]$Only,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$Source = Join-Path $PSScriptRoot 'agents'
if (-not (Test-Path $Source)) {
    Write-Error "$Source not found. Run this script from the repo root."
    exit 1
}

if ($Workspace) { $TargetDir = Join-Path $Workspace '.github\prompts' }
else { $TargetDir = Join-Path $env:APPDATA 'Code\User\prompts' }

if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}

$installed = 0
$skipped = 0

Get-ChildItem -Path $Source -Filter '*.agent.md' | ForEach-Object {
    $name = $_.BaseName -replace '\.agent$', ''
    if ($Only -and $name -ne $Only) { return }

    $dest = Join-Path $TargetDir $_.Name
    if ((Test-Path $dest) -and -not $Force) {
        Write-Host "  Skipped $($_.Name) (already exists - use -Force to overwrite)"
        $skipped++
        return
    }

    Copy-Item -Path $_.FullName -Destination $dest -Force
    Write-Host "  Installed $($_.Name) -> $dest"
    $installed++
}

Write-Host ""
Write-Host "Installed $installed agent(s) to $TargetDir" -ForegroundColor Green
if ($skipped -gt 0) {
    Write-Host "Skipped $skipped agent file(s) (use -Force to overwrite)"
}
Write-Host ""
Write-Host "Reference an agent from t2p-config.yaml via 'refinement.persona_agent: <name>' or 'explore.persona_agent: <name>'."
