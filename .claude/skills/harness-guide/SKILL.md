---
name: harness-guide
description: Cómo ampliar el harness de Claude Code de este repositorio (hooks, agentes, skills, reglas, permisos y MCP). Úsala al crear o modificar cualquier archivo de .claude/, CLAUDE.md o .mcp.json, o cuando se pida automatizar un comportamiento de Claude.
user-invocable: false
---

# Ampliar el harness

Elige el mecanismo por lo que necesitas garantizar:

| Necesitas | Usa |
| :- | :- |
| Que ocurra siempre, sin depender del modelo | Hook, o `permissions` si es permitir o denegar |
| Que Claude lo sepa en todas las sesiones | `CLAUDE.md` |
| Que lo sepa solo al tocar ciertos archivos | Regla con `paths` en `.claude/rules/` |
| Un procedimiento que se repite | Skill |
| Trabajo aislado, con sus herramientas y su contexto | Agente |
| Muchos agentes con un flujo fijo | Workflow en `.claude/workflows/` |
| Acceso a un sistema externo | Servidor MCP |

Las skills `factory*` solo dicen quién hace qué en este harness. El proceso, los estados y los comandos están en `knowledge/README.md`, que comparten los dos harness: cámbialos allí, no los copies en una skill.

Antes de escribir, lee la referencia que corresponda:

- [Hooks](references/hooks.md): añadir o cambiar el comportamiento de un evento.
- [Agentes y skills](references/agents-and-skills.md): campos, convenciones y errores habituales.
- [MCP y permisos](references/mcp-and-permissions.md): servidores, credenciales y reglas.

Después de cualquier cambio, ejecuta `.claude/tests/run.sh`. Tiene que terminar con 0 fallidas.

Los campos y eventos cambian entre versiones. Si algo no aparece en estas referencias, consulta https://code.claude.com/docs/en/ en lugar de suponerlo: Claude Code ignora sin avisar los campos de agente que no reconoce.
