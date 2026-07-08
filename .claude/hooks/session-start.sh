#!/bin/bash
set -euo pipefail

# Only run in Claude Code remote (web) sessions
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

AGENTS_DIR="${HOME}/.claude/agents"
TASTE_SKILL_URL="https://raw.githubusercontent.com/Leonxlnx/taste-skill/main/skills/taste-skill/SKILL.md"

mkdir -p "$AGENTS_DIR"

# Install the taste (UI design) skill globally so it's available in this session
if curl -fsSL \
  --cacert "${HTTPS_PROXY_CA_BUNDLE:-/etc/ssl/certs/ca-certificates.crt}" \
  -o "$AGENTS_DIR/taste.md" \
  "$TASTE_SKILL_URL" 2>/dev/null; then
  echo "taste skill installed to $AGENTS_DIR/taste.md"
else
  # Fallback: copy from the committed file in this repo
  REPO_SKILL="${CLAUDE_PROJECT_DIR:-$(pwd)}/.claude/agents/taste.md"
  if [ -f "$REPO_SKILL" ]; then
    cp "$REPO_SKILL" "$AGENTS_DIR/taste.md"
    echo "taste skill installed from repo fallback"
  else
    echo "Warning: could not install taste skill" >&2
  fi
fi
