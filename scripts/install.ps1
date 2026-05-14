[CmdletBinding()]
param(
    [string]$CodexHome = "$HOME\\.codex",
    [switch]$ConfigureMatlabMcp = $true
)

$ErrorActionPreference = "Stop"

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

function Add-Or-ReplaceMatlabBlock {
    param(
        [string]$ConfigPath,
        [string]$ServerExe,
        [string]$MatlabRoot
    )

    $newBlock = @"
[mcp_servers.matlab]
command = '$ServerExe'
args = [
  '--matlab-root',
  '$MatlabRoot',
  '--matlab-display-mode',
  'desktop',
]
tool_timeout_sec = 600
env_vars = ['WINDIR']
"@

    if (-not (Test-Path -LiteralPath $ConfigPath)) {
        $parent = Split-Path -Parent $ConfigPath
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent | Out-Null
        }
        Set-Content -LiteralPath $ConfigPath -Value $newBlock -Encoding UTF8
        return "created"
    }

    $content = Get-Content -LiteralPath $ConfigPath -Raw
    $pattern = '(?ms)^\[mcp_servers\.matlab\]\r?\n.*?(?=^\[|\Z)'

    if ($content -match $pattern) {
        $updated = [regex]::Replace($content, $pattern, $newBlock + "`r`n")
        Set-Content -LiteralPath $ConfigPath -Value $updated -Encoding UTF8
        return "updated"
    }

    if ($content.Length -gt 0 -and -not $content.EndsWith("`n")) {
        $content += "`r`n"
    }

    $content += "`r`n" + $newBlock + "`r`n"
    Set-Content -LiteralPath $ConfigPath -Value $content -Encoding UTF8
    return "appended"
}

$repoRoot = Split-Path -Parent $PSScriptRoot

Write-Step "Verifying repo-local Codex surfaces"
Ensure-RepoSurface -Path (Join-Path $repoRoot ".agents\\skills\\codex-toolbox\\SKILL.md")
Ensure-RepoSurface -Path (Join-Path $repoRoot ".agents\\plugins\\marketplace.json")
Ensure-RepoSurface -Path (Join-Path $repoRoot "plugins\\codex-toolbox\\.codex-plugin\\plugin.json")

Write-Step "Repo-local skill and plugin surfaces are present"

$matlabExe = "C:\Users\R\.matlab\agentic-toolkits\bin\matlab-mcp-core-server.exe"
$matlabRoot = "D:\Program Files\MATLAB\R2024b"
$configPath = Join-Path $CodexHome "config.toml"

if ($ConfigureMatlabMcp) {
    if ((Test-Path -LiteralPath $matlabExe) -and (Test-Path -LiteralPath $matlabRoot)) {
        Write-Step "Detected local MATLAB toolkit and MATLAB root"
        $result = Add-Or-ReplaceMatlabBlock -ConfigPath $configPath -ServerExe $matlabExe -MatlabRoot $matlabRoot
        Write-Step "MATLAB MCP block $result at $configPath"
    }
    else {
        Write-Step "Skipped MATLAB MCP wiring because the expected local toolkit or MATLAB root was not found"
    }
}
else {
    Write-Step "Skipped MATLAB MCP wiring by request"
}

Write-Step "Done"
