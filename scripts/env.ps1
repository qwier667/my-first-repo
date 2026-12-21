# Dot-source this file:  . .\scripts\env.ps1
# It activates the project's portable JDK 17 in the CURRENT shell only.
$repo = Split-Path -Parent $PSScriptRoot
$toolsRoot = Join-Path (Split-Path -Parent $repo) "tools"
$jdk17 = Join-Path $toolsRoot "runtime\jdk17\jdk-17.0.21.1+2"
$mysql8Home = Join-Path $toolsRoot "runtime\mysql8\mysql-8.0.46-winx64"

if (-not (Test-Path -LiteralPath (Join-Path $jdk17 "bin\java.exe"))) {
  throw "Portable JDK 17 not found at $jdk17"
}
if (-not (Test-Path -LiteralPath (Join-Path $mysql8Home "bin\mysql.exe"))) {
  throw "Portable MySQL 8 not found at $mysql8Home"
}

$env:STOMA_JDK17_HOME = $jdk17
$env:JAVA_HOME = $jdk17
$env:STOMA_MYSQL8_HOME = $mysql8Home
$env:STOMA_MYSQL8_PORT = "3307"
$env:Path = "$(Join-Path $jdk17 'bin');$(Join-Path $mysql8Home 'bin');$env:Path"

$envFile = Join-Path $repo ".env"
if (Test-Path -LiteralPath $envFile) {
  Get-Content -LiteralPath $envFile | Where-Object { $_ -match "^[A-Z0-9_]+=" } | ForEach-Object {
    $key, $value = $_.Split("=", 2)
    [Environment]::SetEnvironmentVariable($key, $value, "Process")
  }
}

Write-Host "JDK 17:      $jdk17"
Write-Host "MySQL 8:     $mysql8Home (port 3307)"
Write-Host "Local .env:  loaded/ignored by git"
