#!/bin/bash
# Instala skills de Claude Code por tema.
# Uso: bash instalar-skills.sh [web] [envivo] [hardware] [ciencia]     sin argumentos: todos
# Solo necesita git. Funciona en macOS y Linux, sin sudo.
# Carpeta de destino: $VIDEO_TOOLS_HOME (por defecto ~/video-tools)
set -euo pipefail

[ $# -gt 0 ] || set -- web envivo hardware ciencia
for t in "$@"; do
  case "$t" in web|envivo|hardware|ciencia) ;; *) echo "Tema desconocido: $t (web, envivo, hardware, ciencia)" >&2; exit 2 ;; esac
done

. "$(cd "$(dirname "$0")" && pwd)/versiones.sh"
DEST=${VIDEO_TOOLS_HOME:-$HOME/video-tools}
SKILLS=$HOME/.claude/skills
command -v git >/dev/null || { echo "Falta git" >&2; exit 1; }
mkdir -p "$DEST" "$SKILLS"
DEST=$(cd "$DEST" && pwd)
cd "$DEST"

# Descarga de un repositorio solo las skills pedidas, en un commit exacto, y las enlaza.
# No pisa nada que no sea un enlace a $DEST.
skills() { # repositorio commit base skill...    (base: carpeta que contiene las skills)
  local repo=$1 commit=$2 base=$3 dir s origen enlace; shift 3
  dir=$(basename "$repo")
  if [ ! -d "$dir/.git" ]; then
    git init -q "$dir"
    git -C "$dir" remote add origin "https://github.com/$repo"
  fi
  if [ "$(git -C "$dir" rev-parse -q --verify HEAD || true)" != "$commit" ]; then
    # SOLO=1: baja únicamente las carpetas pedidas (para repositorios enormes)
    if [ "${SOLO:-0}" = 1 ]; then git -C "$dir" sparse-checkout set "${@/#/$base/}"; fi
    git -C "$dir" fetch -q --depth 1 --filter=blob:none origin "$commit"
    git -C "$dir" checkout -q --detach "$commit"
  fi
  for s in "$@"; do
    origen=$DEST/$dir/$base/$s; enlace=$SKILLS/$s
    [ -f "$origen/SKILL.md" ] || { echo "Falta $origen/SKILL.md" >&2; exit 1; }
    if [ -L "$enlace" ]; then
      case "$(readlink "$enlace")" in "$DEST"/*) ;; *) echo "! $enlace apunta a otro sitio; no lo toco"; continue ;; esac
    elif [ -e "$enlace" ]; then echo "! $enlace ya existe; no lo toco"; continue; fi
    ln -sfn "$origen" "$enlace"
    echo "skill $s"
  done
}

for t in "$@"; do
  echo "== $t"
  case "$t" in
    web)
      skills CloudAI-X/threejs-skills "$THREEJS_SKILLS" skills threejs-fundamentals threejs-geometry threejs-shaders threejs-textures threejs-postprocessing threejs-performance
      skills greensock/gsap-skills "$GSAP_SKILLS" skills gsap-core gsap-timeline gsap-scrolltrigger gsap-performance
      skills addyosmani/web-quality-skills "$WEB_QUALITY" skills seo core-web-vitals accessibility ;;
    envivo)
      skills rheadsh/audiovisual-production-skills "$AV_SKILLS" . td-glsl td-glsl-vertex td-pops td-python sc-designer ;;
    hardware)
      skills wedsamuel1230/arduino-skills "$ARDUINO_SKILLS" skills sensing-and-measurement runtime-and-control connectivity-and-deployment interface-and-bus-debugging power-and-battery-systems safety-hazard-analysis ;;
    ciencia)
      SOLO=1 skills K-Dense-AI/scientific-agent-skills "$CIENCIA_SKILLS" skills tellurium ;;
  esac
done
echo "Listo. Si Claude Code no ve las skills, reinícialo."
