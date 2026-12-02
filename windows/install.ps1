# CCN Drive Tiny, Windows installer: makes the drop folder, gives it a drive letter, installs the
# uploader and starts it at every sign-in (a shortcut in the user's Startup folder).
# No administrator rights, no drivers. Start it with install.cmd (double-click).
# © Computational Classnotes · CC BY-NC-SA 4.0
# By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory

$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$App  = Join-Path $env:LOCALAPPDATA 'CCN Drive Tiny'
$Cfg  = Join-Path $App 'config.json'
$Url  = 'https://www.wolframcloud.com/obj/ccn/DriveKernel'

Write-Host 'CCN Drive Tiny: installation'
New-Item -ItemType Directory -Force -Path (Join-Path $App 'Drive') | Out-Null

if (Test-Path -LiteralPath $Cfg) {
  Write-Host 'A configuration already exists; it is kept.'
  $letter = (Get-Content -LiteralPath $Cfg -Raw | ConvertFrom-Json).letter
} else {
  $id  = Read-Host 'Your CCN Drive ID (given by CCN)'
  $sec = Read-Host 'Your CCN Drive key (given by CCN; not shown)' -AsSecureString
  $key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
  $used = (Get-PSDrive -PSProvider FileSystem).Name
  $letter = @('K','J','L','M','N','P','Q','R','S','T','U','V','W','X','Y','Z') | Where-Object { $_ -notin $used } | Select-Object -First 1
  if (-not $letter) { throw 'No free drive letter.' }
  [ordered]@{ url = $Url; id = $id; key = $key; letter = $letter } | ConvertTo-Json | Set-Content -LiteralPath $Cfg -Encoding UTF8
  # the folder under LOCALAPPDATA is the user's own; keep the key file to this user alone
  & icacls.exe $Cfg /inheritance:r /grant:r "$($env:USERDOMAIN)\$($env:USERNAME):(R,W)" | Out-Null
}

Copy-Item -LiteralPath (Join-Path $Here 'ccn-drive-uploader.ps1') -Destination (Join-Path $App 'ccn-drive-uploader.ps1') -Force

# the drive's name in File Explorer
$icons = "HKCU:\Software\Classes\Applications\Explorer.exe\Drives\$letter\DefaultLabel"
New-Item -Force -Path $icons | Out-Null
Set-ItemProperty -Path $icons -Name '(default)' -Value 'CCN Drive'

# start at every sign-in, hidden
$startup = [Environment]::GetFolderPath('Startup')
$shell = New-Object -ComObject WScript.Shell
$lnk = $shell.CreateShortcut((Join-Path $startup 'CCN Drive Tiny.lnk'))
$lnk.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$lnk.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$(Join-Path $App 'ccn-drive-uploader.ps1')`""
$lnk.WindowStyle = 7
$lnk.Save()

Start-Process -WindowStyle Hidden -FilePath $lnk.TargetPath -ArgumentList $lnk.Arguments
Write-Host ''
Write-Host "Done. Drive $letter`: (CCN Drive) is in File Explorer and in every Save dialogue."
Write-Host 'Files put on it are sent to CCN and then moved to its Uploaded folder.'
Write-Host "Log: $App\CCN Drive Tiny.log"
