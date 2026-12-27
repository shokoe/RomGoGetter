#!/usr/bin/env bash
# Status RomGoGetter.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

LOCK_FILE="$ROOT/.romgogetter.lock"
PID=""

if [ -f "$LOCK_FILE" ]; then
  PID="$(cat "$LOCK_FILE" 2>/dev/null || true)"
  if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
    echo "[romgogetter] status: RUNNING"
    echo "[romgogetter] pid: $PID"
    ps -p "$PID" -o pid,etime,cmd --no-headers 2>/dev/null || true
    exit 0
  fi
fi

# Fallback: szukaj procesu po nazwie
FOUND="$(pgrep -af "RomGoGetter_v.*\.pyw" || true)"
if [ -n "$FOUND" ]; then
  echo "[romgogetter] status: RUNNING (bez lockfile)"
  echo "$FOUND"
  exit 0
fi

echo "[romgogetter] status: STOPPED"
[ -n "$PID" ] && echo "[romgogetter] stale lock pid: $PID"
exit 0
