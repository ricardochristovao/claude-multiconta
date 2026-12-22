# Runs with a fake Claude.exe, so it checks our scripts and not the real app. Windows PowerShell 5.1.
$ErrorActionPreference = 'Continue'; $bad = 0
$dir = Join-Path $PSScriptRoot '..\skills\claude-multiconta\scripts\windows' | Resolve-Path
$T = Join-Path $env:TEMP ('mc ' + [guid]::NewGuid().ToString('N').Substring(0, 6)); $desk = Join-Path $T 'desk'; $app = Join-Path $T 'app'
New-Item -ItemType Directory -Force -Path $desk, $app | Out-Null
$env:MULTICONTA_HOME = Join-Path $T 'home'; $env:MULTICONTA_SHORTCUTS = $desk; $env:MULTICONTA_EXE = Join-Path $app 'Claude.exe'
# Like the real app: writes to the profile and keeps a lock in LOCALAPPDATA.
Add-Type -OutputType WindowsApplication -OutputAssembly $env:MULTICONTA_EXE -TypeDefinition @'
using System; using System.IO; using System.Threading;
class P { static int Main(string[] a) {
  string d = null; foreach (var x in a) if (x.StartsWith("--user-data-dir=")) d = x.Substring(16);
  var l = Path.Combine(Environment.GetEnvironmentVariable("LOCALAPPDATA"), "fake-claude.lock");
  try { var f = new FileStream(l, FileMode.OpenOrCreate, FileAccess.ReadWrite, FileShare.None);
    if (d != null) File.WriteAllText(Path.Combine(d, "Local State"), "{}");
    Thread.Sleep(120000); GC.KeepAlive(f); } catch (IOException) { return 0; }
  return 0; } }
'@
function Mc { $o = & powershell -NoProfile -ExecutionPolicy Bypass -File "$dir\multiconta.ps1" @args 2>&1 | Out-String; $script:rc = $LASTEXITCODE; $o }
function Go([string]$n, [switch]$Force) { $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$env:MULTICONTA_HOME\_bin\launch.ps1", '-Root', "$env:MULTICONTA_HOME\$n", '-Quiet'); if ($Force) { $a += '-Force' }; (& powershell @a 2>&1 | Out-String).Trim() }
function Check([string]$n, $c, $detail) { if ($c) { "ok    $n" } else { "FAIL  $n  [$detail]"; $script:bad = 1 } }
foreach ($f in Get-ChildItem "$dir\*.ps1") { $e = $null; [void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$null, [ref]$e); Check "syntax $($f.Name)" ($e.Count -eq 0) $e }
$o = Mc doctor; Check 'doctor' ($rc -eq 0) $o
$main = Start-Process $env:MULTICONTA_EXE -PassThru; Start-Sleep 1
$o = Mc test; Check 'test passes with the primary open' ($rc -eq 0) $o
$o = Mc create -Label 'My Work' -Color purple; Check 'creates shortcut' ($rc -eq 0 -and (Test-Path "$desk\Claude My Work.lnk")) $o
$o = Mc create -Label Base -Color yellow -Primary; Check 'creates primary' ($rc -eq 0) $o
$o = Mc create -Label 'My Work' -Color purple; Check 'refuses duplicate' ($rc -ne 0) $o
$o = Mc create -Label 'a;b' -Color purple; Check 'refuses bad name' ($rc -ne 0) $o
$o = Mc create -Label Tres -Color banana; Check 'refuses bad color' ($rc -ne 0) $o
Add-Type -AssemblyName System.Drawing; $ic = New-Object System.Drawing.Icon "$env:MULTICONTA_HOME\My-Work\icon.ico", 256, 256; Check 'icon is readable' ($ic.Width -gt 0) $ic
$o = Go 'My-Work'; Check 'warns before first sign-in' ($o -match 'login-conflict') $o
$o = Go 'My-Work' -Force; Check 'opens the account' ($o -match 'started:') $o
$o = Go 'My-Work'; Check 'does not open twice' ($o -match 'running:') $o
$o = Go 'Base'; Check 'finds the primary' ($o -match "running:$($main.Id)") $o
$o = Mc list; Check 'list shows both running' (([regex]::Matches($o, 'running')).Count -eq 2) $o
$o = Mc remove -Label 'My Work'; Check 'refuses to remove while open' ($rc -ne 0) $o
Get-Process Claude -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $env:MULTICONTA_EXE } | Stop-Process -Force; Start-Sleep 1
Start-Process "$desk\Claude My Work.lnk"; $n = 0; for ($i = 0; $i -lt 30 -and $n -eq 0; $i++) { Start-Sleep 1; $n = @(Get-Process Claude -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $env:MULTICONTA_EXE }).Count }; Check 'desktop shortcut works' ($n -eq 1) $n
Get-Process Claude -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $env:MULTICONTA_EXE } | Stop-Process -Force; Start-Sleep 1
$o = Mc remove -Label 'My Work'; Check 'removes and keeps data' ($rc -eq 0 -and -not (Test-Path "$desk\Claude My Work.lnk") -and (Test-Path "$env:MULTICONTA_HOME\My-Work\profile")) $o
exit $bad
