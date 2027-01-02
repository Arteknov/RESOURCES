#!/bin/bash
# Instala plugins y herramientas de trabajo para Claude Code.
# Uso: bash instalar-agentes.sh [ponytail] [pstack] [gstack] [claude-mem] [skillspector] [agent-reach]
#      sin argumentos: todos
# Necesita claude y git; gstack necesita bun, y las dos últimas, uv. Mac o Linux, sin sudo.
# Las skills de Matt Pocock se activan en claude.ai: «Skills For Real Engineers».
set -euo pipefail

[ $# -gt 0 ] || set -- ponytail pstack gstack claude-mem skillspector agent-reach
for t in "$@"; do
  case "$t" in ponytail|pstack|gstack|claude-mem|skillspector|agent-reach) ;; *) echo "No conozco: $t" >&2; exit 2 ;; esac
done

. "$(cd "$(dirname "$0")" && pwd)/versiones.sh"
export DO_NOT_TRACK=1   # sin estadísticas de uso durante la instalación
unset CLAUDE_PLUGIN_ROOT CLAUDE_PLUGIN_DATA
PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"
for c in claude git; do command -v "$c" >/dev/null || { echo "Falta $c" >&2; exit 1; }; done

FALLOS=""
plugin() { # repositorio plugin@catálogo
  claude plugin marketplace add "$1" </dev/null >/dev/null && claude plugin install "$2" </dev/null >/dev/null
}
instalar() {
  case "$1" in
    ponytail) plugin DietrichGebert/ponytail ponytail@ponytail ;;
    pstack) plugin cursor/plugins pstack@cursor-plugins ;;
    claude-mem) # queda apagado: guarda todo lo que hace Claude, también datos de clientes
      if claude plugin list </dev/null | grep -q 'claude-mem@thedotmack'; then return 0; fi
      plugin thedotmack/claude-mem claude-mem@thedotmack &&
        claude plugin disable claude-mem@thedotmack </dev/null >/dev/null ;;
    gstack) # con prefijo gstack- para no chocar con otras skills
      command -v bun >/dev/null || { echo "Falta bun: https://bun.sh" >&2; return 1; }
      local d=$HOME/.claude/skills/gstack
      if [ ! -e "$d" ]; then
        git init -q "$d" && git -C "$d" remote add origin https://github.com/garrytan/gstack.git &&
          git -C "$d" fetch -q --depth 1 origin "$GSTACK" && git -C "$d" checkout -q --detach "$GSTACK" || return 1
      fi
      "$d/bin/gstack-config" set telemetry off &&
        (cd "$d" && ./setup -q --host claude --prefix --no-browser --no-team \
          --no-plan-tune-hooks --no-timeline-stop-hook </dev/null >/dev/null) &&
        plugin garrytan/gstack gstack@gstack ;;
    skillspector)
      command -v uv >/dev/null || { echo "Falta uv: https://docs.astral.sh/uv" >&2; return 1; }
      uv tool install -q --python 3.13 "$SKILLSPECTOR" ;;
    agent-reach) # solo canales sin inicio de sesión
      command -v uv >/dev/null || { echo "Falta uv: https://docs.astral.sh/uv" >&2; return 1; }
      uv tool install -q "$AGENT_REACH" && agent-reach setup >/dev/null ;;
  esac
}

for t in "$@"; do
  if instalar "$t"; then echo "✓ $t"; else echo "✗ $t" >&2; FALLOS="$FALLOS $t"; fi
done
[ -z "$FALLOS" ] || { echo "No se instaló:$FALLOS" >&2; exit 1; }
echo "Listo. Abre una sesión nueva de Claude Code para usarlos."
