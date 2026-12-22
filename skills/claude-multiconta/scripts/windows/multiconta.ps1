# claude-multiconta for Windows (BETA). Windows PowerShell 5.1 or later.
param(
  [Parameter(Position = 0)][string]$Command = 'help',
  [string]$Label, [string]$Color, [switch]$Primary, [switch]$WithProfile
)
. (Join-Path $PSScriptRoot 'common.ps1')
if ($env:MULTICONTA_SHORTCUTS) { $Desk = $env:MULTICONTA_SHORTCUTS } else { $Desk = [Environment]::GetFolderPath('Desktop') }
$Colors = @{ purple = '#8247DB'; yellow = '#F2B521'; blue = '#2F6FED'; green = '#2E9E5B'; pink = '#E0529C'; red = '#D43A3A'; cyan = '#1AA5B8'; graphite = '#4A4F5A' }

function Fail([string]$Text) { [Console]::Error.WriteLine("ERROR: $Text"); exit 1 }
function Need-Exe { $e = Get-ClaudeExe; if (-not $e) { Fail 'Claude desktop is not installed.' }; return $e }
function Need-Label { if ($Label -notmatch '^[A-Za-z0-9][A-Za-z0-9 _-]{0,29}$') { Fail 'names take unaccented letters, digits, spaces, - and _ (up to 30)' } }
function Get-Hex { if ($Colors[$Color]) { return $Colors[$Color] }; if ($Color -match '^#[0-9A-Fa-f]{6}$') { return $Color }; Fail "invalid color: $Color" }
function Get-Root { Join-Path $McHome ($Label -replace ' ', '-') }
function Get-Link { Join-Path $Desk "Claude $Label.lnk" }

# A colored tile with the first letter of the name, stored as a PNG inside an .ico file.
function New-Icon([string]$Hex, [string]$Letter, [string]$Out) {
  Add-Type -AssemblyName System.Drawing
  $bmp = New-Object System.Drawing.Bitmap 256, 256
  $g = [System.Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
  $path = New-Object System.Drawing.Drawing2D.GraphicsPath; $d = 112
  $path.AddArc(8, 8, $d, $d, 180, 90); $path.AddArc(248 - $d, 8, $d, $d, 270, 90)
  $path.AddArc(248 - $d, 248 - $d, $d, $d, 0, 90); $path.AddArc(8, 248 - $d, $d, $d, 90, 90); $path.CloseFigure()
  $brush = New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml($Hex)); $g.FillPath($brush, $path)
  $font = New-Object System.Drawing.Font 'Segoe UI', 150, ([System.Drawing.FontStyle]::Bold), ([System.Drawing.GraphicsUnit]::Pixel)
  $fmt = New-Object System.Drawing.StringFormat; $fmt.Alignment = 'Center'; $fmt.LineAlignment = 'Center'
  $g.DrawString($Letter.ToUpper(), $font, [System.Drawing.Brushes]::White, (New-Object System.Drawing.RectangleF 0, 0, 256, 262), $fmt)
  $ms = New-Object System.IO.MemoryStream; $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png); $png = $ms.ToArray()
  $g.Dispose(); $bmp.Dispose()
  $fs = [System.IO.File]::Create($Out); $w = New-Object System.IO.BinaryWriter $fs
  $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]1)
  $w.Write([byte]0); $w.Write([byte]0); $w.Write([byte]0); $w.Write([byte]0); $w.Write([uint16]1); $w.Write([uint16]32)
  $w.Write([uint32]$png.Length); $w.Write([uint32]22); $w.Write($png); $w.Close()
}

switch ($Command) {
  'doctor' {
    $exe = Need-Exe
    "Windows: $([Environment]::OSVersion.Version)"; "PowerShell: $($PSVersionTable.PSVersion)"
    "Claude: $((Get-Item -LiteralPath $exe).VersionInfo.FileVersion)"
    if ($exe -like '*\WindowsApps\*') { 'Install type: MSIX' } else { 'Install type: classic' }
    "Accounts folder: $McHome"; "Shortcuts go to: $Desk"; 'Running Claudes:'
    foreach ($p in @(Get-ClaudeMain $exe)) { $n = '(primary)'; if ($p.CommandLine -match '--user-data-dir') { $n = '(separate profile)' }; "  pid $($p.ProcessId)  $n" }
  }
  'test' {
    $exe = Need-Exe
    $others = @(Get-ClaudeMain $exe).Count
    $root = Join-Path $McHome ('_test-' + [guid]::NewGuid().ToString('N').Substring(0, 8)); $prof = Join-Path $root 'profile'; $ok = $false; $why = ''
    try {
      Start-Account $exe $root
      for ($i = 0; $i -lt 30 -and -not $ok; $i++) { Start-Sleep -Milliseconds 500; $ok = [bool](Find-Account $exe $prof) -and (Test-Path -LiteralPath (Join-Path $prof 'Local State')) }
      # The lock makes a second instance leave quietly, so check that it is still there a little later.
      if ($ok) { Start-Sleep -Seconds 4; $ok = [bool](Find-Account $exe $prof) }
    } catch { $why = " ($($_.Exception.Message))" }
    # Only processes of the throwaway profile.
    Get-CimInstance Win32_Process -Filter "Name='claude.exe'" | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($root) } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    Start-Sleep -Seconds 2; Remove-Item -LiteralPath $root -Recurse -Force -ErrorAction SilentlyContinue
    if (-not $ok) { Fail "this Claude version did not open a separate profile$why. Stop here." }
    'OK: Claude opens separate profiles on this PC.'
    if ($others -eq 0) { 'Note: open your usual Claude and run the test again. Some versions only refuse the second one when the first is open.' }
  }
  'create' {
    [void](Need-Exe); Need-Label; $hex = Get-Hex; $root = Get-Root; $link = Get-Link
    if ((Test-Path -LiteralPath $link) -or (Test-Path -LiteralPath (Join-Path $root 'account.json'))) { Fail "already exists: Claude $Label" }
    New-Item -ItemType Directory -Force -Path $root | Out-Null
    $bin = Join-Path $McHome '_bin'; New-Item -ItemType Directory -Force -Path $bin | Out-Null
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'common.ps1'), (Join-Path $PSScriptRoot 'launch.ps1') -Destination $bin -Force
    $ico = Join-Path $root 'icon.ico'; New-Icon $hex $Label.Substring(0, 1) $ico
    @{ label = $Label; primary = [bool]$Primary } | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $root 'account.json') -Encoding UTF8
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
    $s.TargetPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$(Join-Path $bin 'launch.ps1')`" -Root `"$root`""
    $s.IconLocation = "$ico,0"; $s.WindowStyle = 7; $s.Description = "Claude $Label"; $s.Save()
    "Created: $link"
  }
  'list' {
    $exe = Get-ClaudeExe
    foreach ($f in @(Get-ChildItem -Path (Join-Path $McHome '*\account.json') -ErrorAction SilentlyContinue)) {
      $c = Get-Content -Raw -LiteralPath $f.FullName | ConvertFrom-Json; $prof = ''; if (-not $c.primary) { $prof = Join-Path (Join-Path $McHome $f.Directory.Name) 'profile' }
      $state = ''; if ($exe) { $p = Find-Account $exe $prof; if ($p) { $state = "running (pid $($p.ProcessId))" } }
      $kind = 'separate'; if ($c.primary) { $kind = 'primary' }; "$($c.label)`t$kind`t$state"
    }
  }
  'remove' {
    Need-Label; $root = Get-Root; $link = Get-Link
    if (-not (Test-Path -LiteralPath (Join-Path $root 'account.json'))) { Fail "not found: Claude $Label" }
    $c = Get-Content -Raw -LiteralPath (Join-Path $root 'account.json') | ConvertFrom-Json; $exe = Get-ClaudeExe
    if (-not $c.primary -and $exe -and (Find-Account $exe (Join-Path $root 'profile'))) { Fail "quit Claude $Label first" }
    Add-Type -AssemblyName Microsoft.VisualBasic
    if (Test-Path -LiteralPath $link) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($link, 'OnlyErrorDialogs', 'SendToRecycleBin') }
    if ($WithProfile -and -not $c.primary) { [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory($root, 'OnlyErrorDialogs', 'SendToRecycleBin'); 'Shortcut and account data are in the Recycle Bin.' }
    else { Remove-Item -LiteralPath (Join-Path $root 'account.json'); "Shortcut removed. Account data kept: $root" }
  }
  default {
    @'
claude-multiconta for Windows (beta)
  multiconta.ps1 doctor
  multiconta.ps1 test
  multiconta.ps1 create -Label NAME -Color COLOR [-Primary]
  multiconta.ps1 list
  multiconta.ps1 remove -Label NAME [-WithProfile]
Colors: purple yellow blue green pink red cyan graphite or "#RRGGBB"
'@
  }
}
