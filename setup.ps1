#!/usr/bin/env pwsh

<#
.SYNOPSIS
Setup validation script for the SemanticModel2Fabric template. Checks prerequisites and guides first run.

.DESCRIPTION
1. Checks Copilot CLI is installed
2. Validates .mcp.json
3. Checks MCP server connectivity
4. Verifies pipeline agent is discoverable
5. Prints the correct invocation command

.EXAMPLE
./setup.ps1

#>

param(
    [string]$PluginPath = (Get-Location),
    [string]$McpPort = "65323"
)

Write-Host "=== SemanticModel2Fabric Setup ===" -ForegroundColor Cyan

# 1. Check Copilot CLI
Write-Host "`n[1/4] Checking Copilot CLI..." -ForegroundColor Yellow
$cliCheck = copilot --version 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "  Copilot CLI not found or not in PATH" -ForegroundColor Red
    Write-Host "  Install from: https://github.com/github/gh-copilot" -ForegroundColor Yellow
    exit 1
}
Write-Host "  Copilot CLI: $cliCheck" -ForegroundColor Green

# 2. Validate .mcp.json
Write-Host "`n[2/4] Validating .mcp.json..." -ForegroundColor Yellow
$mcpPath = Join-Path $PluginPath ".mcp.json"
if (!(Test-Path $mcpPath)) {
    Write-Host "  .mcp.json not found at $mcpPath" -ForegroundColor Red
    Write-Host "  Create .mcp.json pointing to your Power BI MCP server" -ForegroundColor Yellow
    exit 1
}
try {
    $mcp = Get-Content $mcpPath | ConvertFrom-Json
    Write-Host "  .mcp.json valid" -ForegroundColor Green
} catch {
    Write-Host "  Invalid JSON in .mcp.json: $_" -ForegroundColor Red
    exit 1
}

# 3. Check MCP server connectivity
Write-Host "`n[3/4] Checking Power BI MCP server (localhost:$McpPort)..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:$McpPort" -TimeoutSec 3 -ErrorAction Stop
    Write-Host "  MCP server is reachable" -ForegroundColor Green
} catch {
    Write-Host "  MCP server NOT reachable on localhost:$McpPort" -ForegroundColor Red
    Write-Host "  Start the Power BI MCP server before running the pipeline" -ForegroundColor Yellow
    Write-Host "  See: https://github.com/nicholasgasior/powerbi-mcp" -ForegroundColor Gray
    Write-Host "  (Continuing — you can still start it before invoking the agent)" -ForegroundColor Gray
}

# 4. Check pipeline agent file
Write-Host "`n[4/4] Checking pipeline agent..." -ForegroundColor Yellow
$agentPath = Join-Path $PluginPath "pbi-pipeline.agent.md"
if (Test-Path $agentPath) {
    Write-Host "  pbi-pipeline.agent.md found" -ForegroundColor Green
} else {
    Write-Host "  pbi-pipeline.agent.md not found at $agentPath" -ForegroundColor Red
    exit 1
}

Write-Host "`n=== Setup Complete ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANT: Use VS Code Chat to invoke the pipeline (not terminal CLI)" -ForegroundColor Yellow
Write-Host ""
Write-Host "To start:" -ForegroundColor White
Write-Host "  1. Open this repo in VS Code" -ForegroundColor Gray
Write-Host "  2. Open Power BI Desktop with your model" -ForegroundColor Gray
Write-Host "  3. Start the Power BI MCP server" -ForegroundColor Gray
Write-Host "  4. Open VS Code Chat (Ctrl+Shift+I) and run:" -ForegroundColor Gray
Write-Host ""
Write-Host "     @pbi-pipeline Convert '<Model Name>' from '<Workspace>'" -ForegroundColor Green
Write-Host ""
Write-Host "For troubleshooting, see TROUBLESHOOTING.md" -ForegroundColor Gray
