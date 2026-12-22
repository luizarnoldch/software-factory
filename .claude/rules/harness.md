---
paths:
  - ".claude/**"
  - ".mcp.json"
  - "CLAUDE.md"
---

# Cambios en el harness

- Consulta la skill `harness-guide` antes de añadir hooks, agentes, skills, reglas o servidores.
- Ejecuta `.claude/tests/run.sh` después de cada cambio.
- No desactives una protección para salir de un bloqueo. Explica qué te bloquea y deja que decida la persona.
- `CLAUDE.md` y las reglas sin `paths` ocupan contexto en todas las sesiones: que cada línea lo merezca.
