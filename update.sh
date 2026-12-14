#!/usr/bin/env bash
#
# update.sh – Builds the Plattenspieler app (if Node.js is installed), backs up
# the installed copy, copies dist/ into the Spicetify CustomApps folder and
# runs "spicetify apply".
#
# Usage:
#   ./update.sh            # normal update
#   ./update.sh --no-apply # copy only, no "spicetify apply"
#   ./update.sh --restart  # also restart Spotify (Flatpak)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="${SRC_DIR:-$SCRIPT_DIR}"
DEST_DIR="${DEST_DIR:-$HOME/.spicetify/CustomApps/plattenspieler}"
BACKUP_ROOT="${BACKUP_ROOT:-$HOME/.spicetify/CustomApps/.plattenspieler-backups}"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/$TIMESTAMP"

APPLY=true
RESTART=false

for arg in "$@"; do
  case "$arg" in
    --no-apply) APPLY=false ;;
    --restart) RESTART=true ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

echo "==> Plattenspieler Update"
echo "    Source:  $SRC_DIR"
echo "    Target:  $DEST_DIR"
echo

# 1. Build
echo "==> [1/5] Build (npm run check)"
if command -v npm >/dev/null 2>&1 && [[ -f "$SRC_DIR/package.json" ]]; then
  (
    cd "$SRC_DIR"
    [[ -d node_modules ]] || npm ci
    npm run check
  )
  echo "    OK"
else
  echo "    Warning: npm not found, using the existing dist/." >&2
fi
echo

# 2. Check required files
echo "==> [2/5] Checking required files"
for f in manifest.json index.js style.css; do
  if [[ ! -f "$SRC_DIR/dist/$f" ]]; then
    echo "    Error: $SRC_DIR/dist/$f is missing." >&2
    exit 1
  fi
  echo "    found: dist/$f"
done
echo

# 3. Back up the installed version
echo "==> [3/5] Backing up the current installation"
if [[ -d "$DEST_DIR" ]]; then
  mkdir -p "$BACKUP_DIR"
  cp -r "$DEST_DIR"/. "$BACKUP_DIR"/ 2>/dev/null || true
  echo "    Backup in: $BACKUP_DIR"
else
  echo "    No existing installation found, skipping backup."
fi
echo

# 4. Copy files
echo "==> [4/5] Copying files"
mkdir -p "$DEST_DIR"
cp "$SRC_DIR/dist/manifest.json" "$SRC_DIR/dist/index.js" "$SRC_DIR/dist/style.css" "$DEST_DIR"/
echo "    Copied to $DEST_DIR"
echo

# 5. Apply Spicetify
if $APPLY; then
  echo "==> [5/5] spicetify apply"
  if command -v spicetify >/dev/null 2>&1; then
    spicetify apply
  else
    echo "    Warning: 'spicetify' not found in PATH. Run \"spicetify apply\" yourself." >&2
  fi
else
  echo "==> [5/5] Skipped (--no-apply)"
fi
echo

if $RESTART; then
  echo "==> Restarting Spotify (Flatpak)"
  if command -v flatpak >/dev/null 2>&1; then
    flatpak kill com.spotify.Client 2>/dev/null || true
    sleep 1
    flatpak run com.spotify.Client >/dev/null 2>&1 &
    disown
    echo "    Spotify is restarting."
  else
    echo "    Warning: 'flatpak' not found, restart Spotify yourself." >&2
  fi
else
  echo "==> Done. Restart Spotify, or reload the page with Ctrl+R in the DevTools."
fi

echo
echo "Latest backups:"
ls -1t "$BACKUP_ROOT" 2>/dev/null | head -n 5 | sed 's/^/  - /' || true
