$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$envFile = Join-Path $repo ".env"
if (Test-Path -LiteralPath $envFile) {
  Get-Content -LiteralPath $envFile | Where-Object { $_ -match "^MOCK_AI_PORT=" } | ForEach-Object {
    $env:MOCK_AI_PORT = $_.Split("=", 2)[1]
  }
}
$port = if ($env:MOCK_AI_PORT) { [int]$env:MOCK_AI_PORT } else { 8787 }
$conn = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $conn) {
  Write-Host "Mock AI is not listening on port $port."
  exit 0
}
$procInfo = Get-CimInstance Win32_Process -Filter "ProcessId=$($conn.OwningProcess)"
if ($procInfo.CommandLine -notmatch "mock-ai[\\/]server\.mjs") {
  throw "Port $port is owned by another process (PID $($conn.OwningProcess)); refusing to stop it."
}
Stop-Process -Id $conn.OwningProcess
Write-Host "Mock AI stopped (PID $($conn.OwningProcess))."
