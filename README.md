# Herramientas de vídeo y animación para Claude Code

Instala 7 herramientas gratuitas con un solo script. Aquí no se copia su código: el script las descarga de sus repositorios originales, en versiones fijas.

| Herramienta | Para qué sirve | Licencia |
|---|---|---|
| [Lemo-Opuscar](https://github.com/lemomo-ai/lemo-opuscar) | Skill: cortos hechos con código, en muchos estilos | [Ver LICENSE](https://github.com/lemomo-ai/lemo-opuscar/blob/main/LICENSE) |
| [video-shotcraft](https://github.com/Vincentwei1021/video-shotcraft) | Skill: vídeos de producto con Remotion | Apache-2.0 |
| [pixelfx](https://github.com/patch-gg/pixelfx) | Skill: efectos pixel art | MIT |
| [Blender (bpy)](https://pypi.org/project/bpy/) | 3D desde Python, sin interfaz gráfica | GPL |
| [Manim](https://github.com/ManimCommunity/manim) | Animaciones explicativas | MIT |
| [librosa](https://github.com/librosa/librosa) | Análisis de audio y ritmo | ISC |
| [Rapier](https://github.com/dimforge/rapier) | Física 3D en JavaScript | Apache-2.0 |

video-shotcraft usa [Remotion](https://github.com/remotion-dev/remotion/blob/main/LICENSE.md), que tiene licencia propia y puede ser de pago para empresas.

## Instalar

Requisitos: Ubuntu o Debian, Python 3.13, Node 20 o superior y git.

```bash
bash instalar.sh
```

Se instala en `~/video-tools` (se cambia con `VIDEO_TOOLS_HOME`) y las skills se enlazan en `~/.claude/skills`. Se puede ejecutar más de una vez.

En una sesión de Claude Code en la nube, añade este repositorio y pide: «ejecuta instalar.sh».

## Uso

Pídeselo a Claude con tus palabras:

- «Haz un corto estilo art déco sobre mi estudio con Opuscar»
- «Haz un vídeo de producto de mi web con video-shotcraft»
- «Crea una explosión pixel art y expórtala como sprite sheet»

Para usar Manim, librosa o Blender directamente: `~/video-tools/.venv/bin/python`.

## No incluido

- LaTeX, necesario para las fórmulas de Manim.
- Los extras de voz y música de Opuscar.
- El navegador para renderizar. Las sesiones en la nube de Claude Code ya traen Chromium; en otro equipo, ejecuta `sh ~/.claude/skills/lemo-opuscar/scripts/setup.sh deps`.
