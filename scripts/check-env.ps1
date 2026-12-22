$ErrorActionPreference = "Continue"
. (Join-Path $PSScriptRoot "env.ps1")

Write-Host "`n=== JDK 17 (project environment) ===" -ForegroundColor Cyan
& cmd.exe /d /c "java -version 2>&1"

Write-Host "`n=== Maven (running on project JDK) ===" -ForegroundColor Cyan
(& cmd.exe /d /c "mvn -v 2>&1") | Select-Object -First 4

Write-Host "`n=== Node / npm ===" -ForegroundColor Cyan
node --version
npm --version

Write-Host "`n=== MySQL 8 isolated instance ===" -ForegroundColor Cyan
$conn = Get-NetTCPConnection -State Listen -LocalPort 3307 -ErrorAction SilentlyContinue
if ($conn) { Write-Host "3307 listening, PID $($conn.OwningProcess)" } else { Write-Host "3307 NOT listening"; }
$mysqlExe = Join-Path $env:STOMA_MYSQL8_HOME "bin\mysql.exe"
$mysqlArgs = @("--protocol=TCP", "-h", $env:MYSQL8_HOST, "-P", $env:MYSQL8_PORT, "-u", $env:MYSQL8_USER, "--password=$($env:MYSQL8_PASSWORD)", "--batch", "--skip-column-names", "--execute=SELECT VERSION(), @@port, CURRENT_USER(), DATABASE();", $env:MYSQL8_DATABASE)
$mysqlOut = & $mysqlExe @mysqlArgs 2>$null
Write-Host ($mysqlOut -join "`n")

Write-Host "`n=== Mock AI service ===" -ForegroundColor Cyan
try {
  $health = Invoke-RestMethod -Uri "http://$($env:MOCK_AI_HOST):$($env:MOCK_AI_PORT)/health" -TimeoutSec 4
  Write-Host ("mode=$($health.mode); apiKeyRequired=$($health.apiKeyRequired); status=$($health.status)")
} catch {
  Write-Host "Mock AI is not running. Start it with .\scripts\mock-ai-start.ps1"
}

Write-Host "`n=== Postman ===" -ForegroundColor Cyan
$postman = Join-Path $env:LOCALAPPDATA "Postman\Postman.exe"
if (Test-Path -LiteralPath $postman) {
  $v = (Get-Item -LiteralPath $postman).VersionInfo.ProductVersion
  Write-Host "Postman $v installed at $postman"
} else { Write-Host "Postman not found" }

Write-Host "`n=== Git / remote ===" -ForegroundColor Cyan
git --version
git config --global user.name
git config --global user.email
git -C (Split-Path -Parent $PSScriptRoot) log -1 --oneline
