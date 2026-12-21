$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$toolsRoot = Join-Path (Split-Path -Parent $repo) "tools"
$mysqladmin = Join-Path $toolsRoot "runtime\mysql8\mysql-8.0.46-winx64\bin\mysqladmin.exe"
$adminFile = Join-Path $toolsRoot "secrets\mysql8-admin.txt"

if (-not (Test-Path -LiteralPath $adminFile)) {
  throw "Local admin credential file not found: $adminFile"
}
$admin = @{}
Get-Content -LiteralPath $adminFile | Where-Object { $_ -match "^[a-z_]+=" } | ForEach-Object {
  $key, $value = $_.Split("=", 2)
  $admin[$key] = $value
}
& $mysqladmin --protocol=TCP -h 127.0.0.1 -P 3307 -u $admin["root_user"] "--password=$($admin['root_password'])" shutdown 2>$null
Write-Host "MySQL 8.0 (port 3307) shutdown requested."
