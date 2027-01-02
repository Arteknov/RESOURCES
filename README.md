# Herramientas de vídeo, animación y sistemas en vivo para Claude Code

Instala herramientas gratuitas con un solo script. Aquí no se copia su código: el script las descarga de sus repositorios originales, en versiones fijas.

## Vídeo y animación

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

## Sistemas en vivo

| Librerías | Para qué sirven | Licencia |
|---|---|---|
| python-osc | Mensajes OSC con TouchDesigner, Resolume y sensores | Dominio público |
| sacn, stupidArtnet | Enviar DMX por red (sACN y Art-Net) | MIT |
| pymvr, pygdtf | Leer planos de iluminación MVR y fichas GDTF | Ver cada proyecto |
| mediapipe | Seguimiento de cuerpo, manos y cara | Apache-2.0 |
| onnxruntime, supervision | Ejecutar modelos ONNX y contar o seguir objetos | MIT |
| faster-whisper | Subtítulos y transcripción | MIT |
| moderngl | Renderizar shaders GLSL desde Python | MIT |

Van en su propio entorno: `~/video-tools/.venv-vivo/bin/python`. MediaPipe y faster-whisper necesitan descargar un modelo aparte. YOLO de Ultralytics no se incluye porque su licencia es AGPL-3.0.

## Skills por tema

| Tema | Skills | Para qué sirven | Licencia |
|---|---|---|---|
| `web` | [threejs-skills](https://github.com/CloudAI-X/threejs-skills) (6) | Three.js: geometría, shaders, texturas, posprocesado y rendimiento | MIT |
| `web` | [gsap-skills](https://github.com/greensock/gsap-skills) (4) | GSAP, oficial: animación, secuencias y scroll | MIT |
| `web` | [web-quality-skills](https://github.com/addyosmani/web-quality-skills) (3) | SEO, velocidad de carga y accesibilidad | MIT |
| `envivo` | [audiovisual-production-skills](https://github.com/rheadsh/audiovisual-production-skills) (5) | TouchDesigner: shaders, vértices, partículas (POPs) y Python. Sonido con SuperCollider | MIT |
| `hardware` | [arduino-skills](https://github.com/wedsamuel1230/arduino-skills) (6) | Arduino y ESP32: sensores, control, red inalámbrica, conexiones, energía y seguridad | MIT |
| `ciencia` | [scientific-agent-skills](https://github.com/K-Dense-AI/scientific-agent-skills) (1) | Tellurium: simular reacciones bioquímicas y usar sus ritmos como señal | MIT |

Se instalan aparte. Solo hace falta git, en Mac o Linux:

```bash
bash instalar-skills.sh                    # todas
bash instalar-skills.sh envivo hardware    # solo algunos temas
```

Son guías técnicas para Claude; los programas que usan (TouchDesigner, SuperCollider, Tellurium) se instalan aparte. En piezas de Arteknov, el aspecto lo decide la guía de línea visual.

Holografía, naturaleza y otras referencias: [CANDIDATAS.md](CANDIDATAS.md).

## Agentes y plugins

| Herramienta | Para qué sirve | Licencia |
|---|---|---|
| [ponytail](https://github.com/DietrichGebert/ponytail) | Plugin: escribir el mínimo código necesario | MIT |
| [pstack](https://github.com/cursor/plugins) | Plugin: rigor de ingeniería. Lanza subagentes y gasta más | MIT |
| [gstack](https://github.com/garrytan/gstack) | Skills `gstack-…`: producto, revisión y publicación | MIT |
| [claude-mem](https://github.com/thedotmack/claude-mem) | Plugin: memoria entre sesiones. **Se instala apagado** | Apache-2.0 |
| [SkillSpector](https://github.com/NVIDIA/skillspector) | Revisar la seguridad de una skill antes de instalarla | Apache-2.0 |
| [Agent Reach](https://github.com/Panniantong/Agent-Reach) | Leer YouTube, GitHub y otras plataformas, sin publicar | MIT |

```bash
bash instalar-agentes.sh                      # todos
bash instalar-agentes.sh ponytail skillspector   # solo algunos
```

En Mac o Linux. Necesita Claude Code y git; gstack pide además [Bun](https://bun.sh), y SkillSpector y Agent Reach, [uv](https://docs.astral.sh/uv). Los plugins se instalan en su versión actual, no en una fija.

- **gstack, pstack y las skills de Matt Pocock se solapan.** Si dan instrucciones contradictorias: `claude plugin disable pstack@cursor-plugins`.
- **claude-mem** registra todo lo que hace Claude, también datos de clientes. Para encenderlo: `npx claude-mem install --provider claude` y después `npx claude-mem telemetry disable`.
- **Agent Reach** puede reutilizar las sesiones abiertas en el navegador. No conectarlo al Instagram de Arteknov.

## Programas de escritorio

Se instalan en la computadora donde corre cada programa, no con este script:

- **TouchDesigner:** [TDMCP](https://github.com/TouchDesigner/TDMCP), oficial y en beta. Necesita TouchDesigner 2025.33230 o posterior.
- **Resolume:** [servidores MCP](https://resolume.com/support/es/mcp-servers) oficiales, desde la versión 7.26.
- **Blender:** [conector para Claude](https://claude.com/connectors/blender).

Pruébalos con una copia del proyecto, nunca durante un show.

## Instalar en Mac

```bash
git clone https://github.com/Arteknov/RESOURCES.git
cd RESOURCES
bash instalar-mac.sh --revisar   # dice qué haría, sin instalar nada
bash instalar-mac.sh             # sistemas en vivo
bash instalar-mac.sh --video     # además: skills, Manim, librosa, Blender y Rapier
```

| Mac | Qué se instala |
|---|---|
| Apple Silicon, macOS 15 o posterior | Todo |
| Intel, o macOS anterior | Solo OSC, DMX por red, MVR y GDTF |

Necesita unos 3 GB libres, u 8 GB con `--video`. Si falta algún programa usa [Homebrew](https://brew.sh). No pide contraseña de administrador.

## Instalar en Linux o en la nube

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
- «Revisa el SEO y la velocidad de mi web»
- «Crea una explosión pixel art y expórtala como sprite sheet»

Para usar Manim, librosa o Blender directamente: `~/video-tools/.venv/bin/python`.

## No incluido

- LaTeX, necesario para las fórmulas de Manim.
- Los extras de voz y música de Opuscar.
- El navegador para renderizar. Las sesiones en la nube de Claude Code ya traen Chromium; en otro equipo, ejecuta `sh ~/.claude/skills/lemo-opuscar/scripts/setup.sh deps`.
