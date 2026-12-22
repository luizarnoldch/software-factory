---
paths:
  - "**/*.sh"
---

# Scripts de shell

- `#!/usr/bin/env bash` y compatible con Bash 3.2, que es el de macOS.
- Variables entre comillas: `"$var"`. Rutas que puedan empezar por `-`, tras `--`.
- `printf '%s'` para imprimir contenido variable, no `echo`.
- JSON con `jq --arg`, nunca concatenando texto.
- Sin opciones exclusivas de GNU (`sed -i` sin sufijo, `readlink -f`, `date -d`).
- Comprueba con `shellcheck`, si está instalado.
