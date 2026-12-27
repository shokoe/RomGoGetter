#!/usr/bin/env bash
# Stop RomGoGetter.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

LOCK_FILE="$ROOT/.romgogetter.lock"
PID=""

if [ -f "$LOCK_FILE" ]; then
  PID="$(cat "$LOCK_FILE" 2>/dev/null || true)"
fi

if [ -n "$PID" ] && ! kill -0 "$PID" 2>/dev/null; then
  echo "[romgogetter] stale lockfile (PID $PID), usuwam."
  rm -f "$LOCK_FILE"
  PID=""
fi

if [ -z "$PID" ]; then
  PID="$(pgrep -f "RomGoGetter_v.*\.pyw" | head -n1 || true)"
fi

if [ -z "$PID" ]; then
  echo "[romgogetter] nie znaleziono działającej instancji."
  rm -f "$LOCK_FILE"
  exit 0
fi

echo "[romgogetter] zatrzymuję PID $PID..."
kill "$PID" 2>/dev/null || true
for _ in $(seq 1 20); do
  if ! kill -0 "$PID" 2>/dev/null; then
    rm -f "$LOCK_FILE"
    echo "[romgogetter] zatrzymany."
    exit 0
  fi
  sleep 0.2
done

kill -9 "$PID" 2>/dev/null || true
rm -f "$LOCK_FILE"
echo "[romgogetter] zatrzymany (SIGKILL)."
