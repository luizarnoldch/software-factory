---
name: research
description: Investiga cómo funciona una parte del código y devuelve un informe con referencias, sin llenar el contexto de la conversación. Úsala ante preguntas del tipo "¿cómo funciona X?" o "¿dónde se hace Y?" que obliguen a leer muchos archivos.
argument-hint: "<pregunta>"
context: fork
agent: Explore
---

Responde a esta pregunta sobre el repositorio: $ARGUMENTS

1. Busca por varios caminos: nombres, textos visibles, rutas, pruebas y configuración.
2. Sigue el flujo real leyendo el código, desde donde empieza hasta donde termina.
3. Contrasta la documentación con el código. Si no coinciden, vale el código, y dilo.

Devuelve, en este orden:

- **Respuesta** directa, en dos o tres frases.
- **Recorrido**: los pasos del flujo, cada uno con `archivo:línea`.
- **Archivos clave**: los que habría que leer para modificarlo.
- **Dudas**: lo que no has podido confirmar.
