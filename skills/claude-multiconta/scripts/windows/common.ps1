# Shared by multiconta.ps1 and launch.ps1. Windows PowerShell 5.1 compatible; keep this file ASCII.
$ErrorActionPreference = 'Stop'
if ($env:MULTICONTA_HOME) { $McHome = $env:MULTICONTA_HOME } else { $McHome = Join-Path $env:USERPROFILE '.claude-multiconta' }

# The Store-style package folder includes the version, so look it up every time.
function Get-ClaudeExe {
  if ($env:MULTICONTA_EXE) { return $env:MULTICONTA_EXE }
  $pkg = Get-AppxPackage -Name '*Claude*' -ErrorAction SilentlyContinue | Sort-Object { [version]$_.Version } -Descending
  foreach ($p in $pkg) { $e = Join-Path $p.InstallLocation 'app\Claude.exe'; if (Test-Path -LiteralPath $e) { return $e } }
  $old = Join-Path $env:LOCALAPPDATA 'AnthropicClaude\claude.exe'
  if (Test-Path -LiteralPath $old) { return $old }
  return $null
}

# Main processes of the desktop app only. The Claude Code CLI is also called claude.exe and lives elsewhere.
function Get-ClaudeMain([string]$Exe) {
  $dir = Split-Path -Parent $Exe
  Get-CimInstance Win32_Process -Filter "Name='claude.exe'" | Where-Object {
    $_.CommandLine -and $_.CommandLine -notmatch '--type=' -and $_.ExecutablePath -and
    ($_.ExecutablePath -eq $Exe -or ($_.ExecutablePath -like '*\AnthropicClaude\app-*' -and $dir -like '*\AnthropicClaude'))
  }
}

function Find-Account([string]$Exe, [string]$ProfileDir) {
  foreach ($p in @(Get-ClaudeMain $Exe)) {
    if (-not $ProfileDir) { if ($p.CommandLine -notmatch '--user-data-dir') { return $p }; continue }
    # Exact match: the path must end at a quote, a space or the end of the line.
    $rx = '--user-data-dir="?' + [regex]::Escape($ProfileDir) + '"?(\s|$)'
    if (($p.CommandLine -replace '"--user-data-dir', '--user-data-dir') -match $rx) { return $p }
  }
  return $null
}

# A second instance needs its own LOCALAPPDATA: recent versions keep a single-instance lock there.
function Start-Account([string]$Exe, [string]$Root) {
  $local = Join-Path $Root 'local'; $prof = Join-Path $Root 'profile'
  New-Item -ItemType Directory -Force -Path $local, $prof | Out-Null
  $before = $env:LOCALAPPDATA
  try {
    $env:LOCALAPPDATA = $local
    Start-Process -FilePath $Exe -ArgumentList "--user-data-dir=`"$prof`"" | Out-Null
  } finally { $env:LOCALAPPDATA = $before }
}
