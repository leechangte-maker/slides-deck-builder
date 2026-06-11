#!/usr/bin/env bash
# Installer for the slides-deck-builder Claude skill.
# Safe to re-run. Installs the skill + the slides-studio renderer (+ deps).
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_SRC="$REPO_DIR/SKILL.md"
SKILL_DEST="$HOME/.claude/skills/slides-deck-builder"
STUDIO_DEFAULT="$HOME/Tools/slides-studio"
STUDIO_REPO="https://github.com/ziqi-lydia/slides-studio.git"

echo "▶ Installing slides-deck-builder…"

# 1) locate or fetch the slides-studio renderer
if [ -f "$REPO_DIR/editable-slides-generator/scripts/create_slides.py" ]; then
  STUDIO="$REPO_DIR"                       # this repo already contains the renderer (a fork)
elif [ -f "$STUDIO_DEFAULT/editable-slides-generator/scripts/create_slides.py" ]; then
  STUDIO="$STUDIO_DEFAULT"                  # already cloned previously
else
  echo "  • cloning slides-studio → $STUDIO_DEFAULT"
  mkdir -p "$(dirname "$STUDIO_DEFAULT")"
  git clone --depth 1 "$STUDIO_REPO" "$STUDIO_DEFAULT"
  STUDIO="$STUDIO_DEFAULT"
fi
echo "  • renderer: $STUDIO"

# 2) python deps in an isolated venv (create_slides.py also self-installs, but this is cleaner)
if [ ! -d "$STUDIO/.venv" ]; then
  echo "  • creating venv + installing python-pptx, lxml"
  python3 -m venv "$STUDIO/.venv"
  "$STUDIO/.venv/bin/pip" install -q --upgrade pip
  "$STUDIO/.venv/bin/pip" install -q python-pptx lxml
fi

# 3) install the skill where Claude looks for it
mkdir -p "$SKILL_DEST"
cp "$SKILL_SRC" "$SKILL_DEST/SKILL.md"
echo "  • skill installed → $SKILL_DEST/SKILL.md"

cat <<EOF

✅ Done.
Next — open the installed skill and fill its CONFIG block:
   $SKILL_DEST/SKILL.md
     studio_path: $STUDIO
     brand (palette + fonts) and voice — make it yours

Then in Claude Code, just ask for a deck (e.g. "make a 10-slide pitch about X").
EOF
