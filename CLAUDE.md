# Instrucciones del proyecto

<!--
Rellena los apartados marcados con TODO y borra los que no apliquen. Se carga entero en
cada sesión: mantenlo por debajo de unas 150 líneas.
No importa AGENTS.md porque en este repositorio contiene instrucciones propias de Grok.
Si unificas ambos, deja aquí `@AGENTS.md` y el apartado "Claude Code".
-->

## Qué es

TODO: qué hace el proyecto, para quién y con qué tecnologías principales, en dos o tres frases.

## Comandos

| Para | Comando |
| :- | :- |
| Instalar | TODO |
| Desarrollo | TODO |
| Comprobaciones rápidas (lint, tipos) | TODO |
| Pruebas | TODO |
| Una sola prueba | TODO |

## Estructura

TODO: solo lo que no se deduce mirando las carpetas: dónde empieza el flujo, qué no debe depender de qué, dónde va el código nuevo.

## Cómo trabajar

- Responde en español. El código y los identificadores van en inglés.
- Lee el código vecino antes de escribir y sigue sus convenciones, aunque prefieras otras.
- Haz el cambio más pequeño que resuelva lo pedido. Lo que encuentres roto fuera del alcance, menciónalo sin arreglarlo.
- Si la petición es ambigua y la respuesta cambia el resultado, pregunta. Si no, elige lo razonable y dilo.
- Los comentarios explican el porqué, no lo que ya dice el código.
- No añadas dependencias, capas ni opciones de configuración que nadie haya pedido.

## Antes de dar algo por terminado

1. Ejecuta las comprobaciones y las pruebas de lo que has tocado.
2. Relee el diff completo y quita restos de depuración.
3. Informa de lo que ha pasado de verdad: si algo falla o no se ha probado, dilo.

## Particularidades

TODO: lo que sorprendería a alguien nuevo. Por ejemplo, un paso manual, un servicio que hay que arrancar antes o un módulo que no se debe tocar.

## Claude Code

- Delega en `planner` el diseño de cambios que toquen varios archivos, y en `code-reviewer` la revisión antes de abrir un PR.
- Para entender una parte amplia del código, usa la skill `research`: evita llenar esta conversación de archivos leídos.
- Los hooks de `.claude/hooks/` bloquean algunas acciones y explican el motivo. Corrige la causa; no busques otra forma de ejecutar lo mismo.
- La configuración del harness se explica en la skill `harness-guide`.
- `.grok/`, `AGENTS.md` y el `README.md` de la raíz son del harness de Grok. No los modifiques al trabajar en el de Claude Code.
