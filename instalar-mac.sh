#!/bin/bash
# Instala en macOS las librerías para sensores, luces, visión, subtítulos y shaders.
# Uso:  bash instalar-mac.sh              sistemas en vivo (~1 GB)
#       bash instalar-mac.sh --video      además: skills, Manim, librosa, Blender y Rapier (~4 GB)
#       bash instalar-mac.sh --revisar    solo dice qué haría; no instala nada
# Carpeta de destino: $VIDEO_TOOLS_HOME (por defecto ~/video-tools). No usa sudo.
# Compatible con el bash 3.2 que trae macOS.
set -euo pipefail

VIDEO=0; REVISAR=0
for a in "$@"; do
  case "$a" in
    --video) VIDEO=1 ;;
    --revisar) REVISAR=1 ;;
    *) echo "Opción desconocida: $a (usa --video o --revisar)" >&2; exit 2 ;;
  esac
done
[ "$(uname -s)" = Darwin ] || { echo "Este script es para macOS. En Linux usa instalar.sh" >&2; exit 1; }

. "$(cd "$(dirname "$0")" && pwd)/versiones.sh"
DEST=${VIDEO_TOOLS_HOME:-$HOME/video-tools}
SKILLS=$HOME/.claude/skills
for p in /opt/homebrew/bin /usr/local/bin "$HOME/.local/bin"; do
  case ":$PATH:" in *":$p:"*) ;; *) [ ! -d "$p" ] || PATH="$PATH:$p" ;; esac
done

# Bajo Rosetta, uname dice x86_64 aunque el chip sea Apple
CHIP=$(uname -m)
if [ "$CHIP" != arm64 ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ]; then
  echo "✗ La Terminal está abierta con Rosetta. Ejecuta: arch -arm64 /bin/bash instalar-mac.sh $*" >&2; exit 1
fi
MACOS=$(sw_vers -productVersion); MAYOR=${MACOS%%.*}
echo "Mac: $CHIP, macOS $MACOS"

IA=0
if [ "$CHIP" = arm64 ] && [ "$MAYOR" -ge 15 ]; then IA=1
else echo "! Visión, subtítulos y shaders necesitan Apple Silicon y macOS 15 o posterior: se omiten."; fi
if [ "$VIDEO" = 1 ] && { [ "$CHIP" != arm64 ] || [ "$MAYOR" -lt 14 ]; }; then
  echo "✗ --video necesita Apple Silicon y macOS 14 o posterior." >&2; exit 1
fi

# Espacio libre
GB=1; [ "$IA" = 0 ] || GB=3; [ "$VIDEO" = 0 ] || GB=8
mirar=$DEST; while [ ! -d "$mirar" ]; do mirar=$(dirname "$mirar"); done
LIBRE=$(($(df -Pk "$mirar" | awk 'NR==2 {print $4}') / 1048576))
echo "Espacio libre: $LIBRE GB (hacen falta $GB GB)"
[ "$LIBRE" -ge "$GB" ] || { echo "✗ No hay espacio suficiente." >&2; exit 1; }

# Qué falta
FALTA=""
if command -v uv >/dev/null; then PY=uv
elif command -v python3.13 >/dev/null; then PY=python3.13
else PY=uv; FALTA="uv"; fi
if [ "$VIDEO" = 1 ]; then
  command -v node >/dev/null && command -v npm >/dev/null || FALTA="$FALTA node"
  command -v ffmpeg >/dev/null || FALTA="$FALTA ffmpeg"
  command -v pkg-config >/dev/null || FALTA="$FALTA pkgconf"
  pkg-config --exists cairo 2>/dev/null || FALTA="$FALTA cairo"
  xcode-select -p >/dev/null 2>&1 || { echo "✗ Faltan las herramientas de Apple. Ejecuta: xcode-select --install" >&2; exit 1; }
fi
[ -z "$FALTA" ] || echo "Se instalará con Homebrew: $FALTA"

if [ "$REVISAR" = 1 ]; then
  echo "Se instalaría en: $DEST"
  echo "Librerías: ${VIVO_BASE[*]}"
  [ "$IA" = 0 ] || echo "           ${VIVO_IA[*]}"
  [ "$VIDEO" = 0 ] || echo "Vídeo: ${PY_PKGS[*]} $RAPIER + skills Opuscar, ShotCraft y pixelfx"
  echo "Revisión terminada; no se instaló nada."; exit 0
fi

if [ -n "$FALTA" ]; then
  command -v brew >/dev/null || { echo "✗ Falta Homebrew. Instálalo desde https://brew.sh y repite." >&2; exit 1; }
  # shellcheck disable=SC2086
  brew install $FALTA
fi

mkdir -p "$DEST"; cd "$DEST"

entorno() { # carpeta paquetes...
  local v=$1; shift
  if [ "$PY" = uv ]; then
    [ -x "$v/bin/python" ] || uv venv --quiet --python 3.13 "$v"
    uv pip install --quiet --python "$v/bin/python" "$@"
  else
    [ -x "$v/bin/python" ] || "$PY" -m venv "$v"
    "$v/bin/python" -m pip install -q --disable-pip-version-check "$@"
  fi
}
bajar() { # url carpeta commit
  [ -d "$2/.git" ] || git init -q "$2"
  [ "$(git -C "$2" rev-parse -q --verify HEAD || true)" = "$3" ] && return 0
  GIT_LFS_SKIP_SMUDGE=1 git -C "$2" fetch -q --depth 1 "$1" "$3"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$2" checkout -q --detach "$3"
}
enlazar() { # origen enlace; no pisa nada que no sea un enlace a $DEST
  if [ -L "$2" ]; then
    case "$(readlink "$2")" in "$DEST"/*) ;; *) echo "! $2 apunta a otro sitio; no lo toco"; return 0 ;; esac
  elif [ -e "$2" ]; then echo "! $2 ya existe; no lo toco"; return 0; fi
  ln -sfn "$1" "$2"
}

echo "== Sistemas en vivo"
if [ "$IA" = 1 ]; then entorno .venv-vivo "${VIVO_BASE[@]}" "${VIVO_IA[@]}"
else entorno .venv-vivo "${VIVO_BASE[@]}"; fi

if [ "$VIDEO" = 1 ]; then
  echo "== Skills y vídeo (tarda unos minutos)"
  mkdir -p "$SKILLS"
  bajar https://github.com/lemomo-ai/lemo-opuscar lemo-opuscar "$OPUSCAR"
  bajar https://github.com/Vincentwei1021/video-shotcraft video-shotcraft "$SHOTCRAFT"
  bajar https://github.com/patch-gg/pixelfx pixelfx "$PIXELFX"
  enlazar "$DEST/lemo-opuscar/plugin/skills/lemo-opuscar" "$SKILLS/lemo-opuscar"
  enlazar "$DEST/video-shotcraft" "$SKILLS/video-shotcraft"
  enlazar "$DEST/pixelfx/skills/pixelfx" "$SKILLS/pixelfx"
  enlazar "$DEST/lemo-opuscar" "$HOME/lemo-opuscar"
  entorno .venv "${PY_PKGS[@]}"
  npm install --prefix "$DEST" --no-audit --no-fund --loglevel=error "$RAPIER"
  (cd video-shotcraft/template && npm ci --no-audit --no-fund --loglevel=error)
fi

echo "== Comprobación"
IA=$IA PYTHONWARNINGS=ignore .venv-vivo/bin/python - <<'PY'
import importlib, os, socket
mods = ["sacn", "stupidArtnet", "pymvr", "pygdtf"]
if os.environ["IA"] == "1":
    mods += ["moderngl", "onnxruntime", "mediapipe", "faster_whisper", "supervision"]
for m in mods:
    importlib.import_module(m)
from pythonosc.udp_client import SimpleUDPClient
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(("127.0.0.1", 0)); s.settimeout(3)
SimpleUDPClient("127.0.0.1", s.getsockname()[1]).send_message("/arteknov/prueba", 1.0)
assert s.recv(99).startswith(b"/arteknov/prueba")
print("sistemas en vivo:", len(mods) + 1, "librerías cargadas, OSC local correcto")
PY
if [ "$VIDEO" = 1 ]; then
  PYTHONWARNINGS=ignore .venv/bin/python -c 'import manim, librosa; print("manim", manim.__version__, "| librosa", librosa.__version__)'
  .venv/bin/python -c 'import bpy; print("blender", bpy.app.version_string)'
  echo "Para renderizar con Opuscar falta un paso: sh \"$SKILLS/lemo-opuscar/scripts/setup.sh\" deps"
fi
echo "Listo. Python para tus proyectos: $DEST/.venv-vivo/bin/python"
