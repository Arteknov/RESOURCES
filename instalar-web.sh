#!/bin/bash
# Atajo: instala solo las skills de web
exec bash "$(cd "$(dirname "$0")" && pwd)/instalar-skills.sh" web
