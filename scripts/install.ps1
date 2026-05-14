[CmdletBinding()]
param(
    [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME ".codex" }),
    [switch]$ConfigureMatlabMcp = $true,
    [string]$MatlabMcpServer = $env:MATLAB_MCP_SERVER,
    [string]$MatlabRoot = $env:MATLAB_ROOT,
    [string]$MatlabDisplayMode = $(if ($env:MATLAB_DISPLAY_MODE) { $env:MATLAB_DISPLAY_MODE } else { "desktop" }),
    [int]$ToolTimeoutSec = $(if ($env:TOOL_TIMEOUT_SEC) { [int]$env:TOOL_TIMEOUT_SEC } else { 600 })
)

$ErrorActionPreference = "Stop"

# Keep Windows PowerShell 5.1 and PowerShell 7+ on UTF-8 so Chinese paths and
# localized terminal output do not become mojibake on Chinese Windows systems.
if ($env:OS -eq "Windows_NT" -and (Get-Command chcp.com -ErrorAction SilentlyContinue)) {
    chcp.com 65001 > $null
}
$script:Utf8NoBomEncoding = New-Object System.Text.UTF8Encoding $false
[Console]::InputEncoding = $script:Utf8NoBomEncoding
[Console]::OutputEncoding = $script:Utf8NoBomEncoding
$OutputEncoding = $script:Utf8NoBomEncoding

function Set-Utf8NoBomContent {
    param(
        [string]$Path,
        [string]$Value
    )
    [System.IO.File]::WriteAllText($Path, $Value, $script:Utf8NoBomEncoding)
}

function Write-Step {
    param([string]$Message)
    Write-Host "[codex-toolbox] $Message"
}

function Ensure-RepoSurface {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        throw "Missing required repo surface: $Path"
    }
}

function Escape-TomlSingleQuotedString {
    param([string]$Value)
    return $Value -replace "'", "''"
}

function Add-Or-ReplaceMatlabBlock {
    param(
        [string]$ConfigPath,
        [string]$ServerExe,
        [string]$MatlabRoot,
        [string]$MatlabDisplayMode,
        [int]$ToolTimeoutSec
    )

    $escapedServerExe = Escape-TomlSingleQuotedString -Value $ServerExe
    $escapedMatlabRoot = Escape-TomlSingleQuotedString -Value $MatlabRoot
    $escapedDisplayMode = Escape-TomlSingleQuotedString -Value $MatlabDisplayMode

    $newBlock = @"
[mcp_servers.matlab]
command = '$escapedServerExe'
args = [
  '--matlab-root',
  '$escapedMatlabRoot',
  '--matlab-display-mode',
  '$escapedDisplayMode',
]
tool_timeout_sec = $ToolTimeoutSec
"@

    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        $parent = Split-Path -Parent $ConfigPath
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent | Out-Null
        }
        Set-Utf8NoBomContent -Path $ConfigPath -Value $newBlock
        return "created"
    }

    $content = Get-Content -LiteralPath $ConfigPath -Raw
    $pattern = '(?ms)^\[mcp_servers\.matlab\]\r?\n.*?(?=^\[|\Z)'

    if ($content -match $pattern) {
        $updated = [regex]::Replace($content, $pattern, $newBlock + "`r`n")
        Set-Utf8NoBomContent -Path $ConfigPath -Value $updated
        return "updated"
    }

    if ($content.Length -gt 0 -and -not $content.EndsWith("`n")) {
        $content += "`r`n"
    }

    $content += "`r`n" + $newBlock + "`r`n"
    Set-Utf8NoBomContent -Path $ConfigPath -Value $content
    return "appended"
}

function Find-MatlabMcpServer {
    $candidates = @(
        (Join-Path $HOME ".matlab/agentic-toolkits/bin/matlab-mcp-core-server.exe"),
        (Join-Path $HOME ".matlab/agentic-toolkits/bin/matlab-mcp-core-server")
    )
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate) {
            return $candidate
        }
    }
    return $null
}

function Find-MatlabRoot {
    $candidates = @(
        "D:/Program Files/MATLAB/R2024b",
        "C:/Program Files/MATLAB/R2024b",
        "/usr/local/MATLAB/R2026a",
        "/usr/local/MATLAB/R2025b",
        "/usr/local/MATLAB/R2025a",
        "/usr/local/MATLAB/R2024b",
        "/opt/MATLAB/R2026a",
        "/opt/MATLAB/R2025b",
        "/opt/MATLAB/R2025a",
        "/opt/MATLAB/R2024b"
    )
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate -PathType Container) {
            return $candidate
        }
    }
    return $null
}

$repoRoot = Split-Path -Parent $PSScriptRoot

Write-Step "Verifying repo-local Codex surfaces"
Ensure-RepoSurface -Path (Join-Path $repoRoot ".agents/skills/codex-toolbox/SKILL.md")
Ensure-RepoSurface -Path (Join-Path $repoRoot ".agents/plugins/marketplace.json")
Ensure-RepoSurface -Path (Join-Path $repoRoot "plugins/codex-toolbox/.codex-plugin/plugin.json")

Write-Step "Repo-local skill and plugin surfaces are present"

if (-not $MatlabMcpServer) {
    $MatlabMcpServer = Find-MatlabMcpServer
}
if (-not $MatlabRoot) {
    $MatlabRoot = Find-MatlabRoot
}

$configPath = Join-Path $CodexHome "config.toml"

if ($ConfigureMatlabMcp) {
    if ($MatlabMcpServer -and $MatlabRoot -and (Test-Path -LiteralPath $MatlabMcpServer) -and (Test-Path -LiteralPath $MatlabRoot -PathType Container)) {
        Write-Step "Detected local MATLAB toolkit and MATLAB root"
        $result = Add-Or-ReplaceMatlabBlock -ConfigPath $configPath -ServerExe $MatlabMcpServer -MatlabRoot $MatlabRoot -MatlabDisplayMode $MatlabDisplayMode -ToolTimeoutSec $ToolTimeoutSec
        Write-Step "MATLAB MCP block $result at $configPath"
    }
    else {
        Write-Step "Skipped MATLAB MCP wiring. Set MATLAB_MCP_SERVER and MATLAB_ROOT to enable it on this machine."
    }
}
else {
    Write-Step "Skipped MATLAB MCP wiring by request"
}

Write-Step "Done"
