#!/usr/bin/env bash
# career-ops setup script
# Run: bash setup.sh (or chmod +x setup.sh && ./setup.sh)

set -e

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  career-ops — Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ── Check prerequisites ──────────────────────────────────────

check_cmd() {
  if ! command -v "$1" &>/dev/null; then
    echo "ERROR: $1 is required but not installed."
    echo "  $2"
    exit 1
  fi
}

check_cmd node "Install Node.js 18+: https://nodejs.org"
check_cmd npm "Comes with Node.js: https://nodejs.org"

echo "[1/4] Prerequisites OK (node $(node -v), npm $(npm -v))"

# Check for Claude Code
if command -v claude &>/dev/null; then
  echo "       Claude Code: $(claude --version 2>/dev/null || echo 'installed')"
else
  echo ""
  echo "WARNING: Claude Code CLI not found."
  echo "  Install it: npm install -g @anthropic-ai/claude-code"
  echo "  Or see: https://docs.anthropic.com/en/docs/claude-code"
  echo "  (You can still set up, but won't be able to run /career-ops commands)"
  echo ""
fi

# ── Install dependencies ─────────────────────────────────────

echo "[2/4] Installing npm dependencies..."
npm install --silent

echo "       Installing Playwright Chromium (for PDF generation)..."
npx playwright install chromium --with-deps 2>/dev/null || npx playwright install chromium

# ── Create directory structure ───────────────────────────────

echo "[3/4] Creating directory structure..."

mkdir -p data/scan-logs
mkdir -p reports
mkdir -p output
mkdir -p jds
mkdir -p batch/logs
mkdir -p batch/tracker-additions
mkdir -p interview-prep
mkdir -p config

# Create .gitkeep files for empty directories
for dir in reports output jds batch/logs batch/tracker-additions; do
  [ -f "$dir/.gitkeep" ] || touch "$dir/.gitkeep"
done

# ── Create starter files from templates ──────────────────────

echo "[4/4] Preparing starter files..."

if [ ! -f "config/profile.yml" ]; then
  cp config/profile.example.yml config/profile.yml
  echo "       Created config/profile.yml (edit with your details)"
fi

if [ ! -f "portals.yml" ]; then
  cp templates/portals.example.yml portals.yml
  echo "       Created portals.yml (edit search queries for your roles)"
fi

if [ ! -f "data/applications.md" ]; then
  cat > data/applications.md << 'TRACKER'
# Applications Tracker

| # | Date | Company | Role | Score | Status | PDF | Report | Notes |
|---|------|---------|------|-------|--------|-----|--------|-------|
TRACKER
  echo "       Created data/applications.md (empty tracker)"
fi

if [ ! -f "data/pipeline.md" ]; then
  cat > data/pipeline.md << 'PIPELINE'
# Pipeline — URL Inbox

## Pending

## Processed
PIPELINE
  echo "       Created data/pipeline.md (empty pipeline)"
fi

if [ ! -f "data/scan-history.tsv" ]; then
  printf "url\tfirst_seen\tportal\ttitle\tcompany\tstatus\n" > data/scan-history.tsv
  echo "       Created data/scan-history.tsv (empty history)"
fi

if [ ! -f "interview-prep/story-bank.md" ]; then
  cat > interview-prep/story-bank.md << 'STORIES'
# STAR+R Story Bank

Stories accumulated across evaluations. Reusable for any interview.

| # | Story | Situation | Task | Action | Result | Reflection |
|---|-------|-----------|------|--------|--------|------------|
STORIES
  echo "       Created interview-prep/story-bank.md"
fi

# ── Configure Claude Code permissions ────────────────────────

SETTINGS_DIR=".claude"
SETTINGS_FILE="$SETTINGS_DIR/settings.local.json"

if [ ! -f "$SETTINGS_FILE" ]; then
  mkdir -p "$SETTINGS_DIR"
  cat > "$SETTINGS_FILE" << 'SETTINGS'
{
  "permissions": {
    "allow": [
      "WebFetch(domain:boards-api.greenhouse.io)",
      "WebSearch"
    ]
  }
}
SETTINGS
  echo "       Created .claude/settings.local.json (auto-approves scan APIs)"
fi

# ── Done ─────────────────────────────────────────────────────

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  Setup complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Next steps:"
echo "  1. cd $(pwd)"
echo "  2. claude"
echo "  3. The system will ask for your CV and details (onboarding)"
echo ""
echo "Or if you already have a CV:"
echo "  - Copy your CV to cv.md"
echo "  - Edit config/profile.yml with your details"
echo "  - Edit portals.yml with your target companies"
echo "  - Run: claude '/career-ops'"
echo ""
echo "Commands:"
echo "  /career-ops              Show all commands"
echo "  /career-ops scan         Scan job portals"
echo "  /career-ops {paste JD}   Full evaluation pipeline"
echo "  /career-ops tracker      See application status"
echo ""
