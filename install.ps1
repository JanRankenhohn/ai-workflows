# Install ticket-to-pr workflow into VS Code (Copilot) prompts or Claude Code commands.
# Usage: .\install.ps1 [-Target vscode|claude] [-Workspace <path>] [-Force]
#
#   -Target vscode      Install .prompt.md files into the VS Code / Copilot prompts folder (default)
#   -Target claude      Install as Claude Code slash commands (frontmatter + tool refs transformed)
#   -Workspace <path>   Install into the workspace instead of the user-level folder:
#                         vscode -> <path>\.github\prompts
#                         claude -> <path>\.claude\commands
#   -Force              Overwrite config file even if it already exists

param(
    [ValidateSet('vscode', 'claude')]
    [string]$Target = 'vscode',
    [string]$Workspace,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

$WorkflowDir = 'workflows\ticket-to-pr'
$Source = Join-Path $PSScriptRoot $WorkflowDir

if (-not (Test-Path $Source)) {
    Write-Error "$Source not found. Run this script from the repo root."
    exit 1
}

# Determine target directory
if ($Target -eq 'claude') {
    if ($Workspace) { $TargetDir = Join-Path $Workspace '.claude\commands' }
    else { $TargetDir = Join-Path $env:USERPROFILE '.claude\commands' }
} else {
    if ($Workspace) { $TargetDir = Join-Path $Workspace '.github\prompts' }
    else { $TargetDir = Join-Path $env:APPDATA 'Code\User\prompts' }
}

if (-not (Test-Path $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}
$TargetAbs = (Resolve-Path $TargetDir).Path

# --- Interactive config setup ---
$configDest = Join-Path $TargetDir 't2p-config.yaml'
$needsSetup = (-not (Test-Path $configDest)) -or $Force

# Default MCP settings
$mcpServers = @{
    jira = @{ enabled = $false; name = "jira" }
    azure_devops = @{ enabled = $false; name = "ado" }
}

if ($needsSetup) {
    Write-Host ""
    Write-Host "=== t2p Workflow Setup ($Target) ===" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Which MCP servers do you have configured?" -ForegroundColor Yellow
    Write-Host ""

    # Jira
    Write-Host "  Enable Jira MCP? Used by /t2p-JIRA, /t2p-REFINE, /t2p-EXPLORE, /t2p-GRILL, /t2p-PLAN, /t2p-REVIEW, /t2p-CREATE-PR."
    Write-Host "  If disabled, the agent will ask you for ticket details instead."
    $jiraChoice = Read-Host "  Enable? (y/N)"
    if ($jiraChoice -match '^[Yy]') {
        $mcpServers.jira.enabled = $true
        $jiraName = Read-Host "  Jira MCP server name (from your mcp.json)"
        if ($jiraName) { $mcpServers.jira.name = $jiraName }
    }

    Write-Host ""

    # Azure DevOps
    Write-Host "  Enable Azure DevOps MCP? Used by /t2p-CREATE-PR."
    Write-Host "  If disabled, you create the PR manually."
    $adoChoice = Read-Host "  Enable? (y/N)"
    if ($adoChoice -match '^[Yy]') {
        $mcpServers.azure_devops.enabled = $true
        $adoName = Read-Host "  Azure DevOps MCP server name (from your mcp.json)"
        if ($adoName) { $mcpServers.azure_devops.name = $adoName }
    }

    Write-Host ""
    Write-Host "Configuration:" -ForegroundColor Green
    Write-Host "  Jira:       $(if ($mcpServers.jira.enabled) { "enabled (server: $($mcpServers.jira.name))" } else { 'disabled' })"
    Write-Host "  Azure DevOps: $(if ($mcpServers.azure_devops.enabled) { "enabled (server: $($mcpServers.azure_devops.name))" } else { 'disabled' })"
    Write-Host ""
} else {
    # Read existing config to get MCP names for tool substitution
    $configContent = Get-Content $configDest -Raw
    if ($configContent -match 'jira:\s*\n\s*enabled:\s*(true|false)') {
        $mcpServers.jira.enabled = $Matches[1] -eq 'true'
    }
    if ($configContent -match 'jira:[\s\S]*?name:\s*"([^"]+)"') {
        $mcpServers.jira.name = $Matches[1]
    }
    if ($configContent -match 'azure_devops:\s*\n\s*enabled:\s*(true|false)') {
        $mcpServers.azure_devops.enabled = $Matches[1] -eq 'true'
    }
    if ($configContent -match 'azure_devops:[\s\S]*?name:\s*"([^"]+)"') {
        $mcpServers.azure_devops.name = $Matches[1]
    }
}

# Strip Copilot-only frontmatter (agent:, tools:) and rewrite prose tool refs for Claude.
function Convert-ForClaude {
    param([string]$Content)
    $lines = $Content -split '\r?\n'
    $out = New-Object System.Collections.Generic.List[string]
    $fm = 0
    $intools = $false
    foreach ($line in $lines) {
        if ($line -eq '---') { $fm++; $out.Add($line); continue }
        if ($fm -eq 1) {
            if ($line -match '^agent:') { continue }
            if ($intools) { if ($line -match '\]') { $intools = $false }; continue }
            if ($line -match '^tools:') { if ($line -match '\]') { continue }; $intools = $true; continue }
            $out.Add($line); continue
        }
        $out.Add($line)
    }
    $result = ($out -join "`n")
    $result = $result.Replace('vscode_askQuestions', 'AskUserQuestion')
    $result = $result.Replace('`askQuestions`', '`AskUserQuestion`')
    $result = $result.Replace('execute/runInTerminal', 'Bash')
    return $result
}

# Point companion-file references at their absolute installed location (Claude only).
function Update-RefsForClaude {
    param([string]$Content, [string]$Abs)
    foreach ($f in @('t2p-workflow.instructions.md', 't2p-spec-template.md', 't2p-config.yaml')) {
        $needle = '`' + $f + '`'
        $repl = '`' + (Join-Path $Abs $f) + '`'
        $Content = $Content.Replace($needle, $repl)
    }
    return $Content
}

# --- Copy and transform files ---
$files = Get-ChildItem -Path $Source -Filter 't2p-*'
$installed = 0
$skipped = 0

foreach ($file in $files) {
    if ($file.Name -eq 't2p-config.yaml') {
        $dest = Join-Path $TargetDir $file.Name
        if ($needsSetup) {
            $content = Get-Content $file.FullName -Raw
            $content = $content -replace '(jira:\s*\n\s*enabled:\s*)false', "`$1$($mcpServers.jira.enabled.ToString().ToLower())"
            $content = $content -replace '(jira:\s*\n\s*enabled:\s*(?:true|false)\s*#[^\n]*\n\s*name:\s*)"[^"]+"', "`$1`"$($mcpServers.jira.name)`""
            $content = $content -replace '(azure_devops:\s*\n\s*enabled:\s*)false', "`$1$($mcpServers.azure_devops.enabled.ToString().ToLower())"
            $content = $content -replace '(azure_devops:\s*\n\s*enabled:\s*(?:true|false)\s*#[^\n]*\n\s*name:\s*)"[^"]+"', "`$1`"$($mcpServers.azure_devops.name)`""
            Set-Content -Path $dest -Value $content -NoNewline
            $installed++
        } else {
            $skipped++
            Write-Host "  Skipped $($file.Name) (already exists - preserving your settings)"
        }
        continue
    }

    $content = Get-Content $file.FullName -Raw
    $outName = $file.Name

    if ($Target -eq 'claude') {
        # Claude commands: drop the .prompt infix so the file becomes /t2p-<STAGE>.
        if ($file.Name -like '*.prompt.md') {
            $outName = $file.Name -replace '\.prompt\.md$', '.md'
            $content = Convert-ForClaude $content
        }
        $content = Update-RefsForClaude $content $TargetAbs
    } else {
        # VS Code / Copilot: substitute MCP server names into the tools frontmatter.
        if ($mcpServers.jira.enabled) {
            $content = $content -replace '__JIRA_MCP__', $mcpServers.jira.name
        } else {
            $content = $content -replace '"__JIRA_MCP__/\*",?\s*', ''
            $content = $content -replace '"__JIRA_MCP__",?\s*', ''
        }

        if ($mcpServers.azure_devops.enabled) {
            $content = $content -replace '__ADO_MCP__', $mcpServers.azure_devops.name
        } else {
            $content = $content -replace '"__ADO_MCP__/\*",?\s*', ''
            $content = $content -replace '"__ADO_MCP__",?\s*', ''
        }

        # Only clean up trailing commas when tool entries were actually removed
        if (-not $mcpServers.jira.enabled -or -not $mcpServers.azure_devops.enabled) {
            $content = $content -replace ',(\s*\])', '$1'
        }
    }

    Set-Content -Path (Join-Path $TargetDir $outName) -Value $content -NoNewline
    $installed++
}

Write-Host ""
Write-Host "Installed $installed files to $TargetDir" -ForegroundColor Green
if ($skipped -gt 0) {
    Write-Host "Skipped $skipped config file(s) (use -Force to overwrite)"
}
Write-Host ""
if ($Target -eq 'claude') {
    Write-Host "Run /t2p-PLAN PROJ-123 in Claude Code to get started."
} else {
    Write-Host "Run /t2p-PLAN PROJ-123 in Copilot Chat to get started."
}
