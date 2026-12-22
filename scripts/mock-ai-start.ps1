$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$server = Join-Path $repo "mock-ai\server.mjs"
$node = (Get-Command node -ErrorAction Stop).Source

$envFile = Join-Path $repo ".env"
if (Test-Path -LiteralPath $envFile) {
  Get-Content -LiteralPath $envFile | Where-Object { $_ -match "^[A-Z0-9_]+=" } | ForEach-Object {
    $key, $value = $_.Split("=", 2)
    [Environment]::SetEnvironmentVariable($key, $value, "Process")
  }
}
$port = if ($env:MOCK_AI_PORT) { [int]$env:MOCK_AI_PORT } else { 8787 }
$hostAddr = if ($env:MOCK_AI_HOST) { $env:MOCK_AI_HOST } else { "127.0.0.1" }

$listening = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue
if ($listening) {
  Write-Host "Mock AI already listening on ${hostAddr}:${port} (PID $($listening.OwningProcess))."
  exit 0
}

$outLog = Join-Path $repo "mock-ai\mock-ai.log"
$errLog = Join-Path $repo "mock-ai\mock-ai.err.log"
$proc = Start-Process -FilePath $node -ArgumentList @("`"$server`"") -WorkingDirectory $repo `
  -WindowStyle Hidden -RedirectStandardOutput $outLog -RedirectStandardError $errLog -PassThru

for ($i = 0; $i -lt 20; $i++) {
  Start-Sleep -Milliseconds 350
  $listening = Get-NetTCPConnection -State Listen -LocalPort $port -ErrorAction SilentlyContinue
  if ($listening) {
    Write-Host "Mock AI started on ${hostAddr}:${port} (PID $($listening.OwningProcess))."
    exit 0
  }
}
throw "Mock AI did not start listening on port $port. Check $errLog"
