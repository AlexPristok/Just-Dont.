param([string]$Cube)
$ErrorActionPreference = 'Stop'
# Reuse the already installed uvx client, without running uvx or starting a server.
$cache = Join-Path $env:LOCALAPPDATA 'uv\cache\archive-v0'
$runtime = Get-CimInstance Win32_Process -Filter "Name='python.exe'" |
    Where-Object {
        $_.ExecutablePath -like "$cache\*\Scripts\python.exe" -and
        $_.CommandLine -match 'blender-mcp.exe' -and
        (Test-Path (Join-Path (Split-Path $_.ExecutablePath) '..\Lib\site-packages\blender_mcp\server.py'))
    } | Select-Object -First 1
if (-not $runtime) { throw 'No active uvx blender-mcp environment found. Use the installed mcp-for-blender Python interpreter directly.' }
$params = @((Join-Path $PSScriptRoot 'blender_bridge_check.py'))
if ($Cube) { $params += @('--cube', $Cube) }
& $runtime.ExecutablePath @params
if ($LASTEXITCODE -ne 0) { throw 'Blender connection check failed' }
