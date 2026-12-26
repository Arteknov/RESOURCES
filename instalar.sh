#!/usr/bin/env bash
# Instala herramientas de vídeo, animación y sistemas en vivo para Claude Code (Ubuntu/Debian).
# Uso: bash instalar.sh        Carpeta de destino: $VIDEO_TOOLS_HOME (por defecto ~/video-tools)
set -euo pipefail

DEST=${VIDEO_TOOLS_HOME:-$HOME/video-tools}
SKILLS=$HOME/.claude/skills

# Versiones probadas
OPUSCAR=439b98af08b04400f8fd8a8dd19cd773c0c96532
SHOTCRAFT=ab34074c46f78e9bce3ea8455203d5c684f136eb
PIXELFX=5294518ce7c72e48b6100a744596e0acf57f2826
PY_PKGS=(manim==0.22.1 librosa==1.1.0 bpy==5.3.1)
# Sensores, luces, visión, subtítulos y shaders (entorno aparte: .venv-vivo)
VIVO_PKGS=(
  faster-whisper==1.2.1 mediapipe==1.5.0 moderngl==5.13.0
  onnxruntime==1.32.0 pygdtf==1.4.5 pymvr==1.0.7 python-osc==2.0.1
  sacn==1.11.0 stupidArtnet==1.6.0 supervision==0.34.3
)
RAPIER=@dimforge/rapier3d-compat@0.21.0

for c in git node npm python3; do
  command -v "$c" >/dev/null || { echo "Falta $c" >&2; exit 1; }
done
python3 -c 'import sys; sys.exit(sys.version_info[:2] != (3, 13))' ||
  { echo "Hace falta Python 3.13 (lo exige Blender/bpy 5.3.1)" >&2; exit 1; }

SUDO=; [ "$(id -u)" = 0 ] || SUDO=sudo
echo "== Paquetes del sistema"
$SUDO apt-get update -qq
$SUDO apt-get install -y -qq ffmpeg libcairo2-dev libpango1.0-dev pkg-config \
  libxkbcommon0 libxi6 libxxf86vm1 libxfixes3 libgl1 libsm6 libegl1 >/dev/null

mkdir -p "$DEST" "$SKILLS"
cd "$DEST"

# Descarga un repositorio en un commit exacto
bajar() { # url carpeta commit
  [ -d "$2/.git" ] || git init -q "$2"
  [ "$(git -C "$2" rev-parse -q --verify HEAD || true)" = "$3" ] && return 0
  GIT_LFS_SKIP_SMUDGE=1 git -C "$2" fetch -q --depth 1 "$1" "$3"
  GIT_LFS_SKIP_SMUDGE=1 git -C "$2" checkout -q --detach "$3"
}
# Crea un enlace sin pisar carpetas reales que ya existan
enlazar() { # origen enlace
  if [ -e "$2" ] && [ ! -L "$2" ]; then echo "! $2 ya existe; no lo toco"; return 0; fi
  ln -sfn "$1" "$2"
}

echo "== Skills: Opuscar, ShotCraft, pixelfx"
bajar https://github.com/lemomo-ai/lemo-opuscar lemo-opuscar "$OPUSCAR"
bajar https://github.com/Vincentwei1021/video-shotcraft video-shotcraft "$SHOTCRAFT"
bajar https://github.com/patch-gg/pixelfx pixelfx "$PIXELFX"
enlazar "$DEST/lemo-opuscar/plugin/skills/lemo-opuscar" "$SKILLS/lemo-opuscar"
enlazar "$DEST/video-shotcraft" "$SKILLS/video-shotcraft"
enlazar "$DEST/pixelfx/skills/pixelfx" "$SKILLS/pixelfx"
enlazar "$DEST/lemo-opuscar" "$HOME/lemo-opuscar"   # donde la skill busca su biblioteca

echo "== Dependencias (en paralelo)"
pids=()
( [ -x .venv/bin/python ] || python3 -m venv .venv
  .venv/bin/pip install -q --disable-pip-version-check "${PY_PKGS[@]}" ) & pids+=($!)
( [ -x .venv-vivo/bin/python ] || python3 -m venv .venv-vivo
  .venv-vivo/bin/pip install -q --disable-pip-version-check "${VIVO_PKGS[@]}" ) & pids+=($!)
( cd lemo-opuscar && { [ -x .venv/bin/python ] || python3 -m venv .venv; } &&
  .venv/bin/pip install -q --disable-pip-version-check -r requirements.txt ) & pids+=($!)
( cd lemo-opuscar && npm ci --no-audit --no-fund --loglevel=error ) & pids+=($!)
( cd video-shotcraft/template && npm ci --no-audit --no-fund --loglevel=error ) & pids+=($!)
( npm install --prefix "$DEST" --no-audit --no-fund --loglevel=error "$RAPIER" ) & pids+=($!)
fallo=0
for p in "${pids[@]}"; do wait "$p" || fallo=1; done
[ "$fallo" = 0 ] || { echo "Falló alguna dependencia (ver arriba)" >&2; exit 1; }

echo "== Comprobación"
.venv/bin/python -c 'import manim, librosa; print("manim", manim.__version__, "| librosa", librosa.__version__)'
.venv/bin/python -c 'import bpy; print("blender", bpy.app.version_string)'
node -e 'import("@dimforge/rapier3d-compat").then(async m => { await m.default.init(); console.log("rapier", m.default.version()) })'
PYTHONWARNINGS=ignore .venv-vivo/bin/python - <<'PY'
import importlib, socket
for m in ("sacn", "stupidArtnet", "pymvr", "pygdtf", "moderngl", "onnxruntime", "mediapipe", "faster_whisper", "supervision"):
    importlib.import_module(m)
from pythonosc.udp_client import SimpleUDPClient
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(("127.0.0.1", 0)); s.settimeout(3)
SimpleUDPClient("127.0.0.1", s.getsockname()[1]).send_message("/arteknov/prueba", 1.0)
assert s.recv(99).startswith(b"/arteknov/prueba")
print("sistemas en vivo: librerías cargadas, OSC local correcto")
PY
for s in lemo-opuscar video-shotcraft pixelfx; do [ -f "$SKILLS/$s/SKILL.md" ] && echo "skill $s"; done
echo "Listo en $DEST. Si Claude Code no ve las skills, reinícialo."
