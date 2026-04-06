# career-ops setup script for Windows PowerShell
# Run: powershell -ExecutionPolicy Bypass -File setup.ps1

$ErrorActionPreference = "Stop"

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "  career-ops — Setup" -ForegroundColor Cyan
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""

# ── Check prerequisites ──────────────────────────────────────

function Check-Command($cmd, $hint) {
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        Write-Host "ERROR: $cmd is required but not installed." -ForegroundColor Red
        Write-Host "  $hint"
        exit 1
    }
}

Check-Command "node" "Install Node.js 18+: https://nodejs.org"
Check-Command "npm" "Comes with Node.js: https://nodejs.org"

$nodeVer = node -v
$npmVer = npm -v
Write-Host "[1/4] Prerequisites OK (node $nodeVer, npm $npmVer)" -ForegroundColor Green

# Check Claude Code
if (Get-Command "claude" -ErrorAction SilentlyContinue) {
    Write-Host "       Claude Code: installed" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "WARNING: Claude Code CLI not found." -ForegroundColor Yellow
    Write-Host "  Install: npm install -g @anthropic-ai/claude-code"
    Write-Host ""
}

# ── Install dependencies ─────────────────────────────────────

Write-Host "[2/4] Installing npm dependencies..." -ForegroundColor Cyan
npm install --silent

Write-Host "       Installing Playwright Chromium..." -ForegroundColor Cyan
npx playwright install chromium

# ── Create directory structure ───────────────────────────────

Write-Host "[3/4] Creating directory structure..." -ForegroundColor Cyan

$dirs = @(
    "data/scan-logs", "reports", "output", "jds",
    "batch/logs", "batch/tracker-additions",
    "interview-prep", "config"
)
foreach ($d in $dirs) {
    if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }
}

foreach ($d in @("reports", "output", "jds", "batch/logs", "batch/tracker-additions")) {
    $gk = Join-Path $d ".gitkeep"
    if (-not (Test-Path $gk)) { New-Item -ItemType File -Path $gk -Force | Out-Null }
}

# ── Create starter files from templates ──────────────────────

Write-Host "[4/4] Preparing starter files..." -ForegroundColor Cyan

if (-not (Test-Path "config/profile.yml")) {
    Copy-Item "config/profile.example.yml" "config/profile.yml"
    Write-Host "       Created config/profile.yml" -ForegroundColor Green
}

if (-not (Test-Path "portals.yml")) {
    Copy-Item "templates/portals.example.yml" "portals.yml"
    Write-Host "       Created portals.yml" -ForegroundColor Green
}

if (-not (Test-Path "data/applications.md")) {
    @"
# Applications Tracker

| # | Date | Company | Role | Score | Status | PDF | Report | Notes |
|---|------|---------|------|-------|--------|-----|--------|-------|
"@ | Set-Content "data/applications.md" -Encoding UTF8
    Write-Host "       Created data/applications.md" -ForegroundColor Green
}

if (-not (Test-Path "data/pipeline.md")) {
    @"
# Pipeline — URL Inbox

## Pending

## Processed
"@ | Set-Content "data/pipeline.md" -Encoding UTF8
    Write-Host "       Created data/pipeline.md" -ForegroundColor Green
}

if (-not (Test-Path "data/scan-history.tsv")) {
    "url`tfirst_seen`tportal`ttitle`tcompany`tstatus" | Set-Content "data/scan-history.tsv" -Encoding UTF8
    Write-Host "       Created data/scan-history.tsv" -ForegroundColor Green
}

if (-not (Test-Path "interview-prep/story-bank.md")) {
    @"
# STAR+R Story Bank

Stories accumulated across evaluations. Reusable for any interview.

| # | Story | Situation | Task | Action | Result | Reflection |
|---|-------|-----------|------|--------|--------|------------|
"@ | Set-Content "interview-prep/story-bank.md" -Encoding UTF8
    Write-Host "       Created interview-prep/story-bank.md" -ForegroundColor Green
}

# ── Claude Code permissions ──────────────────────────────────

$settingsFile = ".claude/settings.local.json"
if (-not (Test-Path $settingsFile)) {
    New-Item -ItemType Directory -Path ".claude" -Force | Out-Null
    @"
{
  "permissions": {
    "allow": [
      "WebFetch(domain:boards-api.greenhouse.io)",
      "WebSearch"
    ]
  }
}
"@ | Set-Content $settingsFile -Encoding UTF8
    Write-Host "       Created .claude/settings.local.json" -ForegroundColor Green
}

# ── Done ─────────────────────────────────────────────────────

Write-Host ""
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "  Setup complete!" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open terminal in this folder"
Write-Host "  2. Run: claude"
Write-Host "  3. The system will ask for your CV and details (onboarding)"
Write-Host ""
Write-Host "Commands:"
Write-Host "  /career-ops              Show all commands"
Write-Host "  /career-ops scan         Scan job portals"
Write-Host "  /career-ops {paste JD}   Full evaluation pipeline"
Write-Host "  /career-ops tracker      See application status"
Write-Host ""
