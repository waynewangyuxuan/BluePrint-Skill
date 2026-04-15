#!/usr/bin/env bash
# BluePrint-Skill — Install / Uninstall
#
# Usage:
#   ./install.sh          # Install skills to ~/.claude/skills/
#   ./install.sh remove   # Uninstall

set -e

REPO_ROOT="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_SKILLS="$HOME/.claude/skills"

# ─── Skill catalog ─────────────────────────────────────
# Each entry: directory (relative to repo root) → skill name
SKILL_DIRS=()
SKILL_NAMES=()
SKILL_DESCS=()
register_skill() { SKILL_DIRS+=("$1"); SKILL_NAMES+=("$2"); SKILL_DESCS+=("$3"); }

register_skill "blueprint-creator" "blueprint-creator" "Create structured AI Blueprints (multi-command skills with contracts, stdlib, orchestration)"

# ─── Uninstall ──────────────────────────────────────────
if [ "$1" = "remove" ]; then
  removed=0
  for name in "${SKILL_NAMES[@]}"; do
    target="$CLAUDE_SKILLS/$name"
    if [ -L "$target" ]; then
      rm "$target"
      removed=$((removed + 1))
    fi
  done

  if [ "$removed" -gt 0 ]; then
    echo ""
    echo "  ◆ BluePrint-Skill — Uninstalled"
    echo ""
    echo "  Removed $removed skill(s) from ~/.claude/skills/"
    echo ""
  else
    echo "  Nothing to remove."
  fi
  exit 0
fi

# ─── Detect existing install ────────────────────────────
MODE="install"
first_name="${SKILL_NAMES[0]}"
first_dir="${SKILL_DIRS[0]}"
if [ -L "$CLAUDE_SKILLS/$first_name" ]; then
  EXISTING="$(readlink "$CLAUDE_SKILLS/$first_name")"
  if [ "$EXISTING" = "$REPO_ROOT/$first_dir" ]; then
    MODE="already"
  else
    MODE="update"
  fi
fi

# ─── Install ────────────────────────────────────────────
mkdir -p "$CLAUDE_SKILLS"

for i in "${!SKILL_NAMES[@]}"; do
  ln -snf "$REPO_ROOT/${SKILL_DIRS[$i]}" "$CLAUDE_SKILLS/${SKILL_NAMES[$i]}"
done

# ─── Output ─────────────────────────────────────────────
case "$MODE" in
  already) TITLE="◆ BluePrint-Skill — Already installed (verified)" ;;
  update)  TITLE="◆ BluePrint-Skill — Updated" ;;
  *)       TITLE="◆ BluePrint-Skill — Installed" ;;
esac

if command -v gum >/dev/null 2>&1; then
  # ─── gum TUI ──────────────────────────────────────
  SKILLS_LINES=""
  for i in "${!SKILL_NAMES[@]}"; do
    SKILLS_LINES+="$(printf "  /%-22s %s" "${SKILL_NAMES[$i]}" "${SKILL_DESCS[$i]}")"$'\n'
  done

  echo ""
  gum style --border double --padding "1 2" --border-foreground 5 \
    "$TITLE" \
    "AI Skills for Claude Code"
  echo ""
  gum style --border rounded --padding "1 2" --border-foreground 4 \
    "Skills:" \
    "" \
    "$SKILLS_LINES"
  gum style --border rounded --padding "1 2" --border-foreground 2 \
    "Get started:" \
    "" \
    "  /blueprint-creator   Build a multi-command AI skill with contracts & orchestration"
  echo ""
else
  # ─── Plain fallback ───────────────────────────────
  echo ""
  echo "  $TITLE"
  echo "  AI Skills for Claude Code"
  echo ""
  echo "  Skills:"
  echo ""
  for i in "${!SKILL_NAMES[@]}"; do
    printf "    /%-22s %s\n" "${SKILL_NAMES[$i]}" "${SKILL_DESCS[$i]}"
  done
  echo ""
  echo "  Get started:"
  echo ""
  echo "    /blueprint-creator   Build a multi-command AI skill with contracts & orchestration"
  echo ""
fi
