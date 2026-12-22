---
name: factory-review
description: Fase Review de la factory. Pasa los e2e, Bruno, el linter y el análisis de vulnerabilidades de un PRD construido, revisa el código y guarda el informe. Úsala cuando se pida revisar un PRD. No corrige código.
argument-hint: "<número o ruta del PRD>"
---

Revisa el PRD: $ARGUMENTS

Sigue la fase Review de [knowledge/README.md](../../../knowledge/README.md). El PRD tiene que estar `construido`; si no, para y dilo. No corrijas código, tampoco lo evidente: anótalo como hallazgo.

1. Ejecuta tú todas las comprobaciones de la [plantilla del informe](../../../knowledge/reviews/_template.md). Lo que falle es un hallazgo.
   - `make review-env` lleva un `timeout` de 600000: la primera construcción tarda. Si fallan los e2e, Bruno no llega a ejecutarse: anótalo así.
   - Si se interrumpe, mira con `docker compose -p factory-review ps -a` si quedó algo, y retíralo.
2. Lanza a la vez `code-reviewer` y `security-auditor`. Dales la ruta del PRD, con qué rama se compara y la lista de archivos nuevos de `git status --short -uall`, que no salen en `git diff`.
3. Comprueba cada hallazgo en el código antes de aceptarlo. Descarta el que no se sostenga.
4. Escribe tú todo lo que va en `knowledge/`: el informe, los hallazgos que se cierran y lo aprendido. Los agentes son de solo lectura.

Si no se cumple la salida, el PRD se queda en `construido` y el veredicto es "vuelve a Build". Termina con el veredicto y los `bug`, y enlaza el informe.
