# PowerShell CI helper: create src-tauri/.env from TAURI_PORTAL_KEY and optional TAURI_API_BASE
param()
if (-not $env:TAURI_PORTAL_KEY) {
  Write-Error "TAURI_PORTAL_KEY is not set in CI environment."
  exit 1
}
$dir = Split-Path -Path "src-tauri/.env" -Parent
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
$tauriApiBase = $env:TAURI_API_BASE
if (-not $tauriApiBase) { $tauriApiBase = 'https://inkai-api.sneppec97.workers.dev' }
@"
# Injected by CI
TAURI_PORTAL_KEY=$($env:TAURI_PORTAL_KEY)
TAURI_API_BASE=$tauriApiBase
"@ | Out-File -FilePath "src-tauri/.env" -Encoding utf8
Write-Output "Created src-tauri/.env (CI injection)."
