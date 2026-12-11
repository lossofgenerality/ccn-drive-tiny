# CCN Drive Tiny, Windows uploader: gives the drop folder its drive letter (Windows' own subst),
# watches it, and sends each finished file to the CCN Cloud (DriveKernel, account ccn); a file that
# has arrived is moved to "Uploaded". Nothing is ever deleted. Started at sign-in by install.ps1.
# Windows PowerShell 5.1 (built into Windows 10 and 11); no modules, no administrator rights.
# © Computational Classnotes · CC BY-NC-SA 4.0
# By Dara O Shayda and Hikari Noor Hoshino (星野ヌール), AI System Programming Laboratory

param([switch]$Once)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$App  = if ($env:CCN_DRIVE_APP) { $env:CCN_DRIVE_APP } else { Join-Path $env:LOCALAPPDATA 'CCN Drive Tiny' }
$Cfg  = Get-Content -LiteralPath (Join-Path $App 'config.json') -Raw | ConvertFrom-Json
$Root = Join-Path $App 'Drive'
$Log  = Join-Path $App 'CCN Drive Tiny.log'
$Max    = if ($Cfg.maxBytes) { [int64]$Cfg.maxBytes } else { 10MB }
$Settle = if ($Cfg.settleSeconds) { [int]$Cfg.settleSeconds } else { 5 }
$Poll   = if ($Cfg.pollSeconds) { [int]$Cfg.pollSeconds } else { 5 }
$Skip   = @('Uploaded', 'Too large')
$Sep    = [string][IO.Path]::DirectorySeparatorChar   # '\' on Windows; lets the tests run elsewhere

function Write-Log([string]$m) {
  Add-Content -LiteralPath $Log -Value ("{0}  {1}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -Encoding UTF8
}

# multipart/form-data: the CCN Cloud drops url-encoded bodies above about 2 MB (found 11 December 2026);
# multipart carries 14 MB and more. Built by hand: Windows PowerShell 5.1 has no -Form.
function Send-Form([string]$url, $fields) {
  $b = 'ccndrive' + [guid]::NewGuid().ToString('N')
  $sb = New-Object Text.StringBuilder
  foreach ($k in $fields.Keys) {
    [void]$sb.Append("--$b`r`nContent-Disposition: form-data; name=`"$k`"`r`n`r`n").Append([string]$fields[$k]).Append("`r`n")
  }
  [void]$sb.Append("--$b--`r`n")
  $payload = [Text.Encoding]::UTF8.GetBytes($sb.ToString())
  Invoke-RestMethod -Uri $url -Method Post -ContentType "multipart/form-data; boundary=$b" -Body $payload -TimeoutSec 180
}

# one uploader at a time
$mutex = New-Object System.Threading.Mutex($false, 'Local\CCNDriveTiny')
if (-not $mutex.WaitOne(0)) { exit 0 }

function Initialize-Drive {
  foreach ($d in @($Root) + ($Skip | ForEach-Object { Join-Path $Root $_ })) {
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d | Out-Null }
  }
  $letter = "$($Cfg.letter):"
  if ($env:OS -eq 'Windows_NT' -and -not (Test-Path -LiteralPath "$letter\")) {
    & subst.exe $letter $Root | Out-Null
    Write-Log "drive $letter given to $Root"
  }
}

function Get-Destination([string]$folder, [string]$rel) {
  $dest = Join-Path (Join-Path $Root $folder) $rel
  if (Test-Path -LiteralPath $dest) {
    $dir  = Split-Path $dest -Parent
    $stem = [IO.Path]::GetFileNameWithoutExtension($dest)
    $ext  = [IO.Path]::GetExtension($dest)
    $dest = Join-Path $dir ("{0} {1}{2}" -f $stem, (Get-Date -Format 'yyyyMMdd-HHmmss'), $ext)
  }
  $parent = Split-Path $dest -Parent
  if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent | Out-Null }
  return $dest
}

function Test-Free([string]$path) {   # not open in another program
  try { $s = [IO.File]::Open($path, 'Open', 'Read', 'None'); $s.Close(); return $true } catch { return $false }
}

function Invoke-Pass {
  $now = Get-Date
  $files = Get-ChildItem -LiteralPath $Root -File -Recurse -Force -ErrorAction SilentlyContinue | Where-Object {
    $rel = $_.FullName.Substring($Root.Length + 1)
    -not ($Skip | Where-Object { $rel -like "$_$Sep*" }) -and
    -not $_.Name.StartsWith('.') -and -not $_.Name.StartsWith('~$') -and
    -not ($_.Attributes -band [IO.FileAttributes]::Hidden) -and
    $_.Extension -notin @('.tmp', '.part', '.crdownload') -and
    ($now - $_.LastWriteTime).TotalSeconds -ge $Settle
  }
  foreach ($f in $files) {
    $rel = $f.FullName.Substring($Root.Length + 1)
    if (-not (Test-Free $f.FullName)) { continue }
    if ($f.Length -gt $Max) {
      Move-Item -LiteralPath $f.FullName -Destination (Get-Destination 'Too large' $rel)
      Write-Log "too large ($($f.Length) bytes), moved to Too large: $rel"
      continue
    }
    try {
      $bytes = [IO.File]::ReadAllBytes($f.FullName)
      $sha = (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
      $fields = [ordered]@{ mode = 'put'; id = $Cfg.id; key = $Cfg.key; name = ($rel.Replace($Sep, '/'));
                 sha256 = $sha; data = [Convert]::ToBase64String($bytes) }
      $r = Send-Form $Cfg.url $fields
      if ($r.ok -eq $true) {
        Move-Item -LiteralPath $f.FullName -Destination (Get-Destination 'Uploaded' $rel)
        Write-Log ("uploaded: $rel" + $(if ($r.address) { " -> $($r.address)" } else { "" }))
      } else {
        Write-Log "not uploaded yet (will retry): $rel :: $($r | ConvertTo-Json -Compress)"
      }
    } catch {
      Write-Log "not uploaded yet (will retry): $rel :: $($_.Exception.Message)"
    }
  }
}

Write-Log "started (drive $($Cfg.letter):, url $($Cfg.url), id $($Cfg.id))"
while ($true) {
  try { Initialize-Drive; Invoke-Pass } catch { Write-Log "pass failed: $($_.Exception.Message)" }
  if ($Once) { break }
  Start-Sleep -Seconds $Poll
}
