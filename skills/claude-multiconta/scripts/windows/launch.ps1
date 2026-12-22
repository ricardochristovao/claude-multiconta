# Behind each shortcut: raises the account if it is open, starts it if not.
param([Parameter(Mandatory = $true)][string]$Root, [switch]$Force, [switch]$Quiet)
. (Join-Path $PSScriptRoot 'common.ps1')

function Show-Message([string]$Text, [string]$Buttons) {
  if ($Quiet) { Write-Output $Text; return 'Cancel' }
  Add-Type -AssemblyName System.Windows.Forms
  return [string][System.Windows.Forms.MessageBox]::Show($Text, 'claude-multiconta', $Buttons, 'Warning')
}

try {
  $conf = Get-Content -Raw -LiteralPath (Join-Path $Root 'account.json') | ConvertFrom-Json
  $exe = Get-ClaudeExe
  if (-not $exe) { [void](Show-Message 'Claude is not installed.' 'OK'); exit 1 }
  $prof = ''; if (-not $conf.primary) { $prof = Join-Path $Root 'profile' }

  $found = Find-Account $exe $prof
  if ($found) {
    Add-Type -Namespace Mc -Name Win -MemberDefinition @'
[DllImport("user32.dll")] public static extern bool SetForegroundWindow(System.IntPtr h);
[DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h, int n);
[DllImport("user32.dll")] public static extern bool IsIconic(System.IntPtr h);
'@
    $h = (Get-Process -Id $found.ProcessId).MainWindowHandle
    if ($h -ne [IntPtr]::Zero) {
      if ([Mc.Win]::IsIconic($h)) { [void][Mc.Win]::ShowWindow($h, 9) }
      [void][Mc.Win]::SetForegroundWindow($h)
    }
    Write-Output "running:$($found.ProcessId)"; exit 0
  }

  if ($conf.primary) {
    $id = $null
    if (-not $env:MULTICONTA_EXE -and $exe -like '*\WindowsApps\*') { $id = (Get-StartApps | Where-Object { $_.AppID -like '*Claude*!*' } | Select-Object -First 1).AppID }
    if ($id) { Start-Process "shell:AppsFolder\$id" } else { Start-Process -FilePath $exe }
  } else {
    $signedIn = @(Get-ChildItem -Path (Join-Path $prof 'claude-code-sessions\*\*') -Directory -ErrorAction SilentlyContinue).Count -gt 0
    if (-not $signedIn -and -not $Force -and @(Get-ClaudeMain $exe).Count -gt 0) {
      $a = Show-Message "This account has not signed in yet and another Claude is open. The sign-in may land in the wrong window.`n`nQuit the other Claude (also from the tray, near the clock) and open this shortcut again.`n`nOK opens it anyway." 'OKCancel'
      if (@($a)[-1] -ne 'OK') { Write-Output 'login-conflict'; exit 0 }
    }
    Start-Account $exe $Root
  }

  for ($i = 0; $i -lt 40; $i++) {
    Start-Sleep -Milliseconds 500
    $p = Find-Account $exe $prof
    if ($p) { Write-Output "started:$($p.ProcessId)"; exit 0 }
  }
  [void](Show-Message 'Claude did not open with this account. Run "multiconta.ps1 test" to check this version.' 'OK'); exit 1
} catch {
  [void](Show-Message "Could not open this account: $($_.Exception.Message)" 'OK'); exit 1
}
