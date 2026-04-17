#!/usr/bin/env bash
# qa-autopilot Phase 1 Recon — mandatory first step
#
# Usage:
#   bash preflight.sh <URL> [OUTPUT_DIR] [SESSION_NAME]
#
# Produces (in OUTPUT_DIR):
#   recon.png           — annotated screenshot of the target page
#   recon-snapshot.txt  — accessibility tree (-i interactive mode)
#   recon-errors.txt    — browser console errors captured on the page
#
# Exits non-zero on any failure so callers can fail fast.

set -euo pipefail

URL="${1:-}"
OUT="${2:-./test-output}"
SESSION="${3:-qa-recon}"

if [[ -z "$URL" ]]; then
  echo "ERROR: URL is required." >&2
  echo "Usage: bash preflight.sh <URL> [OUTPUT_DIR] [SESSION_NAME]" >&2
  exit 2
fi

if ! command -v agent-browser >/dev/null 2>&1; then
  echo "ERROR: agent-browser CLI not found. Install with:" >&2
  echo "  npm i -g agent-browser && agent-browser install" >&2
  exit 127
fi

mkdir -p "$OUT"

cleanup() {
  # Best-effort cleanup — never mask the original exit code.
  agent-browser --session "$SESSION" close >/dev/null 2>&1 || true
}
trap cleanup EXIT

echo ">> Phase 1 Recon — session=$SESSION url=$URL output=$OUT"

echo ">> [1/5] Loading agent-browser skill context"
agent-browser skills get agent-browser >/dev/null

echo ">> [2/5] Opening $URL"
agent-browser --session "$SESSION" open "$URL"

echo ">> [3/5] Waiting for networkidle"
agent-browser --session "$SESSION" wait --load networkidle

echo ">> [4/5] Capturing accessibility snapshot -> $OUT/recon-snapshot.txt"
agent-browser --session "$SESSION" snapshot -i > "$OUT/recon-snapshot.txt"

echo ">> [5/5] Capturing annotated screenshot -> $OUT/recon.png"
agent-browser --session "$SESSION" screenshot --annotate "$OUT/recon.png"

echo ">> Capturing console errors -> $OUT/recon-errors.txt"
agent-browser --session "$SESSION" errors > "$OUT/recon-errors.txt" || true

# Verify the two required evidence files actually exist and are non-empty.
fail=0
for required in "$OUT/recon.png" "$OUT/recon-snapshot.txt"; do
  if [[ ! -s "$required" ]]; then
    echo "ERROR: expected evidence missing or empty: $required" >&2
    fail=1
  fi
done

if [[ $fail -ne 0 ]]; then
  exit 1
fi

echo ""
echo "✅ Preflight complete."
echo "   snapshot : $OUT/recon-snapshot.txt"
echo "   screenshot: $OUT/recon.png"
echo "   errors    : $OUT/recon-errors.txt"
echo ""
echo "Read $OUT/recon-snapshot.txt for real button/input refs before writing any tests."
