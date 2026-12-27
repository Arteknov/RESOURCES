#!/bin/bash
# Instala skills de Claude Code para la web: Three.js, shaders, GSAP, SEO, velocidad y accesibilidad.
# Uso: bash instalar-web.sh       Solo necesita git. Funciona en macOS y Linux, sin sudo.
# Carpeta de destino: $VIDEO_TOOLS_HOME (por defecto ~/video-tools)
set -euo pipefail

. "$(cd "$(dirname "$0")" && pwd)/versiones.sh"
DEST=${VIDEO_TOOLS_HOME:-$HOME/video-tools}
SKILLS=$HOME/.claude/skills
command -v git >/dev/null || { echo "Falta git" >&2; exit 1; }
mkdir -p "$DEST" "$SKILLS"
DEST=$(cd "$DEST" && pwd)
cd "$DEST"

# Descarga un repositorio en un commit exacto
bajar() { # url carpeta commit
  [ -d "$2/.git" ] || git init -q "$2"
  [ "$(git -C "$2" rev-parse -q --verify HEAD || true)" = "$3" ] && return 0
  git -C "$2" fetch -q --depth 1 "$1" "$3"
  git -C "$2" checkout -q --detach "$3"
}
# Enlaza skills sin pisar nada que no sea un enlace a $DEST
enlazar() { # carpeta skill...
  local repo=$1 s origen enlace; shift
  for s in "$@"; do
    origen=$DEST/$repo/skills/$s; enlace=$SKILLS/$s
    [ -f "$origen/SKILL.md" ] || { echo "Falta $origen/SKILL.md" >&2; exit 1; }
    if [ -L "$enlace" ]; then
      case "$(readlink "$enlace")" in "$DEST"/*) ;; *) echo "! $enlace apunta a otro sitio; no lo toco"; continue ;; esac
    elif [ -e "$enlace" ]; then echo "! $enlace ya existe; no lo toco"; continue; fi
    ln -sfn "$origen" "$enlace"
    echo "skill $s"
  done
}

bajar https://github.com/CloudAI-X/threejs-skills threejs-skills "$THREEJS_SKILLS"
bajar https://github.com/greensock/gsap-skills gsap-skills "$GSAP_SKILLS"
bajar https://github.com/addyosmani/web-quality-skills web-quality-skills "$WEB_QUALITY"
enlazar threejs-skills threejs-fundamentals threejs-geometry threejs-shaders threejs-textures threejs-postprocessing threejs-performance
enlazar gsap-skills gsap-core gsap-timeline gsap-scrolltrigger gsap-performance
enlazar web-quality-skills seo core-web-vitals accessibility
echo "Listo. Si Claude Code no ve las skills, reinícialo."
