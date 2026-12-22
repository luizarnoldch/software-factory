---
name: factory-deploy
description: Fase Deploy y monitoreo de la factory. Despliega un PRD revisado con Docker Compose, comprueba lo desplegado y guarda el informe.
argument-hint: "<número o ruta del PRD>"
disable-model-invocation: true
---

Despliega el PRD: $ARGUMENTS

Sigue la fase Deploy y monitoreo de [knowledge/README.md](../../../knowledge/README.md). El PRD tiene que estar `revisado`; si no, para y dilo.

1. Encarga el despliegue al agente `deployer`, con la ruta del PRD.
2. Escribe tú su informe con la [plantilla](../../../knowledge/monitoring/_template.md), también si ha fallado. No mejores sus resultados: lo que no se pudo comprobar se queda como no comprobado.
3. Lo que sirva para cualquier cambio futuro, añádelo a `practices/` con enlace al informe.
4. Si todo está en verde, pasa el PRD a `desplegado`. Si no, déjalo en `revisado`, enseña los `bug`, que vuelven a Build, y pregunta qué hacer con la versión que ha quedado levantada.

No corrijas código en esta fase. Si falta `.env`, lo crea la persona a partir de `.env.example`: no lo crees tú.
