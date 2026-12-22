# MCP y permisos

## Servidores: `.mcp.json`

```json
{
  "mcpServers": {
    "local": { "command": "npx", "args": ["-y", "paquete@1.2.3"], "env": { "TOKEN": "${MI_TOKEN}" } },
    "remoto": { "type": "http", "url": "https://ejemplo.com/mcp", "headers": { "Authorization": "Bearer ${MI_TOKEN}" } }
  }
}
```

- `type`: `http`, `ws`, o `sse` (obsoleto). Sin `type`, es un proceso local. Con `url`, `type` es obligatorio.
- Credenciales: siempre `${VAR}` o `${VAR:-valor}`, nunca escritas en el archivo. Claude Code las toma del entorno en que se inicia, no de `.env`.
- Fija la versión de los paquetes. Con `@latest`, otra persona decide qué código se ejecuta en tu equipo.
- Cada persona aprueba los servidores la primera vez. `claude -p` los carga **sin preguntar**.
- Un servidor MCP recibe lo que Claude le envíe. Antes de añadir uno, comprueba quién lo opera.

## Permisos: `.claude/settings.json`

Se evalúan en orden `deny`, `ask`, `allow`. Las listas de todos los archivos de settings se suman.

| Regla | Efecto |
| :- | :- |
| `Bash(npm run *)` | El `*` va después del subcomando. `Bash(git *)` permitiría todo git |
| `Read(.env)` | A cualquier profundidad. Impide también editarlo |
| `Read(!.env.example)` | Excepción a las reglas `Read` anteriores de la misma lista |
| `Edit(/src/**)` | `/` es la raíz del proyecto; `//` es la del sistema |
| `mcp__servidor__*` | Todas las herramientas de un servidor |

- Las reglas de rutas usan `Read` y `Edit`. `Write(ruta)` y `Grep(ruta)` no tienen efecto.
- Las reglas `Bash` comparan texto: no detienen `/bin/rm` ni `sh -c`. Para límites reales, activa `sandbox`.
- `defaultMode: "bypassPermissions"` no tiene efecto en los settings del proyecto, solo en `~/.claude/settings.json`. Para una sesión sin confirmaciones está `./factory.sh claude`; las reglas `ask` y `deny` y los hooks se aplican igual.
- Lo personal va en `.claude/settings.local.json`, que git ignora.
