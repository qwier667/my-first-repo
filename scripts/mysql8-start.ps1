$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$toolsRoot = Join-Path (Split-Path -Parent $repo) "tools"
$mysqld = Join-Path $toolsRoot "runtime\mysql8\mysql-8.0.46-winx64\bin\mysqld.exe"
$ini = Join-Path $toolsRoot "mysql8\my.ini"

if (-not (Test-Path -LiteralPath $mysqld)) { throw "mysqld.exe not found: $mysqld" }
$listening = Get-NetTCPConnection -State Listen -LocalPort 3307 -ErrorAction SilentlyContinue
if ($listening) {
  Write-Host "MySQL 8.0 already listening on 127.0.0.1:3307 (PID $($listening.OwningProcess))."
  exit 0
}

$proc = Start-Process -FilePath $mysqld -ArgumentList @("--defaults-file=`"$ini`"", "--console") -WindowStyle Hidden -PassThru
for ($i = 0; $i -lt 20; $i++) {
  Start-Sleep -Milliseconds 500
  $listening = Get-NetTCPConnection -State Listen -LocalPort 3307 -ErrorAction SilentlyContinue
  if ($listening) {
    Write-Host "MySQL 8.0 started on 127.0.0.1:3307 (PID $($listening.OwningProcess))."
    exit 0
  }
}
throw "MySQL 8.0 did not begin listening on port 3307. Check mysql-error.log."
