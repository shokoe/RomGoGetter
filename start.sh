#!/usr/bin/env bash
# Start RomGoGetter (GUI) w tle.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

VENV="$ROOT/.venv"
PY="$VENV/bin/python"
LOCK_FILE="$ROOT/.romgogetter.lock"
LOG_DIR="$ROOT/logs"
LOG_FILE="$LOG_DIR/app.log"
APP_FILE=""

mkdir -p "$LOG_DIR"

if [ ! -x "$PY" ]; then
  echo "[romgogetter] brak .venv. Uruchamiam ./install.sh ..."
  ./install.sh
fi

if [ -f "$LOCK_FILE" ]; then
  PID="$(cat "$LOCK_FILE" 2>/dev/null || true)"
  if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
    echo "[romgogetter] już działa (PID $PID). Użyj ./status.sh lub ./stop.sh."
    exit 0
  fi
  rm -f "$LOCK_FILE"
fi

# Wybierz główny plik aplikacji (najnowszy wg nazwy)
APP_FILE="$(ls -1 "$ROOT"/RomGoGetter_v*.pyw 2>/dev/null | sort -V | tail -n1 || true)"
if [ -z "$APP_FILE" ]; then
  echo "[romgogetter] nie znaleziono pliku RomGoGetter_v*.pyw" >&2
  exit 1
fi

echo "[romgogetter] uruchamiam: $(basename "$APP_FILE")"
nohup "$PY" "$APP_FILE" "$@" >> "$LOG_FILE" 2>&1 &
PID=$!
echo "$PID" > "$LOCK_FILE"
sleep 1

if kill -0 "$PID" 2>/dev/null; then
  echo "[romgogetter] uruchomiony (PID $PID). Log: $LOG_FILE"
else
  echo "[romgogetter] nie udało się uruchomić. Ostatnie logi:"
  tail -n 40 "$LOG_FILE" || true
  rm -f "$LOCK_FILE"
  exit 1
fi
