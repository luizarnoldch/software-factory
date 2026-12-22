---
paths:
  - "knowledge/**"
---

# Knowledge

- El contrato es `knowledge/README.md`, y lo comparten los dos harness. No cambies el proceso sin que lo pida la persona.
- El PRD avanza `borrador` → `aprobado` → `construido` → `revisado` → `desplegado`, y solo al cumplirse la salida de la fase. A `aprobado` lo pasa una persona.
- Los hallazgos se buscan con `grep`, así que el formato es exacto: `- [ ] **bug** · ruta:línea · qué falla y en qué caso → qué hacer`. Se cierran con `[x]` y el motivo; no se borran.
- Lo aprendido en Review o en Deploy va a `practices/`, en una línea y con enlace al informe del que sale.
- Los agentes devuelven su informe y la sesión principal escribe estos archivos.
