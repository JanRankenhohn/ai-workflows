# Install all skills from this repo (workflow stages + standalone skills) into an Agent Skills folder.
# SKILL.md is a cross-tool standard, so the same files work in VS Code / Copilot, Claude Code, Cursor, Codex, ...
# Usage: .\install.ps1 [-Dir <path>] [-Force]
#
#   -Dir <path>   Target skills folder (default: ~\.agents\skills). Examples:
#                   ~\.claude\skills             Claude Code
#                   ~\.copilot\skills            VS Code / Copilot
#                   C:\path\to\repo\.agents\skills   workspace-level install
#   -Force        Also overwrite existing *-config.yaml files (otherwise your settings are kept)

param(
    [string]$Dir = (Join-Path $HOME '.agents\skills'),
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# Each workflow subfolder (e.g. workflows\ticket-to-pr\t2p-spec) and each skills\<name> folder is installed as-is.
$sources = @(Get-ChildItem (Join-Path $PSScriptRoot 'workflows') -Directory | Get-ChildItem -Directory) +
    @(Get-ChildItem (Join-Path $PSScriptRoot 'skills') -Directory)

New-Item -ItemType Directory -Path $Dir -Force | Out-Null
$installed = 0

foreach ($src in $sources) {
    $dest = Join-Path $Dir $src.Name
    foreach ($file in Get-ChildItem $src.FullName -Recurse -File) {
        $rel = $file.FullName.Substring($src.FullName.Length + 1)
        $target = Join-Path $dest $rel
        if ($file.Name -like '*-config.yaml' -and (Test-Path $target) -and -not $Force) {
            Write-Host "  Kept existing $($src.Name)\$rel (use -Force to overwrite)"
            continue
        }
        New-Item -ItemType Directory -Path (Split-Path $target) -Force | Out-Null
        Copy-Item $file.FullName $target -Force
    }
    Write-Host "  Installed $($src.Name)"
    $installed++
}

Write-Host ""
Write-Host "Installed $installed folder(s) into $Dir" -ForegroundColor Green

# Stages that no longer exist in this repo. Removed so they don't linger in the command picker.
$retired = @('t2p-plan', 't2p-po-prep', 't2p-refine')
foreach ($name in $retired) {
    $old = Join-Path $Dir $name
    if (Test-Path (Join-Path $old 'SKILL.md')) {
        Remove-Item $old -Recurse -Force
        Write-Host "  Removed retired $name"
    }
}

Write-Host "Configure the ticket-to-pr workflow in $(Join-Path $Dir 't2p\t2p-config.yaml'), then run /t2p-technical-refine PROJ-123 or /t2p-spec PROJ-123."
