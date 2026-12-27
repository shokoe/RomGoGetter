#!/usr/bin/env bash
# Instalacja/przygotowanie środowiska dla RomGoGetter.
set -Eeuo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

VENV="$ROOT/.venv"
PY="$VENV/bin/python"

echo "[romgogetter] katalog: $ROOT"

detect_pkg_manager() {
  if command -v apt-get >/dev/null 2>&1; then echo "apt"; return; fi
  if command -v dnf >/dev/null 2>&1; then echo "dnf"; return; fi
  if command -v pacman >/dev/null 2>&1; then echo "pacman"; return; fi
  if command -v zypper >/dev/null 2>&1; then echo "zypper"; return; fi
  echo "unknown"
}

install_system_deps() {
  local pm
  pm="$(detect_pkg_manager)"
  echo "[romgogetter] wykryty menedżer pakietów: $pm"
  case "$pm" in
    apt)
      sudo apt update
      sudo apt install -y python3-tk aria2
      ;;
    dnf)
      sudo dnf install -y python3-tkinter aria2
      ;;
    pacman)
      sudo pacman -S --needed --noconfirm tk aria2
      ;;
    zypper)
      sudo zypper install -y python3-tk aria2
      ;;
    *)
      echo "[romgogetter] nieznana dystrybucja/menedżer pakietów. Zainstaluj ręcznie: tkinter + aria2." >&2
      return 1
      ;;
  esac
}

if ! command -v python3 >/dev/null 2>&1; then
  echo "[romgogetter] brak python3." >&2
  exit 1
fi

MISSING=0
if ! python3 -c "import tkinter" >/dev/null 2>&1; then
  echo "[romgogetter] brak tkinter (python3-tk)."
  MISSING=1
fi
if ! command -v aria2c >/dev/null 2>&1; then
  echo "[romgogetter] brak aria2c."
  MISSING=1
fi

if [ "$MISSING" -eq 1 ]; then
  echo "[romgogetter] próbuję doinstalować brakujące pakiety systemowe..."
  install_system_deps
fi

# Ponowna weryfikacja tkinter
if ! python3 -c "import tkinter" >/dev/null 2>&1; then
  echo "[romgogetter] tkinter nadal niedostępny. Zainstaluj pakiet tkinter dla Pythona." >&2
  exit 1
fi

if [ ! -x "$PY" ]; then
  echo "[romgogetter] tworzę .venv..."
  python3 -m venv "$VENV"
fi

# Zależności Pythona (requirements.txt)
if [ -f "$ROOT/requirements.txt" ]; then
  "$VENV/bin/pip" install --disable-pip-version-check --upgrade pip
  if ! "$VENV/bin/pip" install --disable-pip-version-check -r "$ROOT/requirements.txt"; then
    echo "[romgogetter] uwaga: nie udało się zainstalować części pakietów pip (opcjonalne funkcje mogą być niedostępne)."
  fi
fi

if command -v aria2c >/dev/null 2>&1; then
  echo "[romgogetter] aria2c: $(command -v aria2c)"
else
  echo "[romgogetter] uwaga: aria2c nadal brak w PATH."
fi

mkdir -p "$ROOT/logs"
echo "[romgogetter] gotowe. Uruchom: ./start.sh"
