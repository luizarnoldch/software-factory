# Despliegue y monitoreo del PRD NNNN

- **Fecha:** AAAA-MM-DD
- **Commit o rama:**
- **Harness:** Claude Code | Grok
- **Veredicto:** desplegado | fallido

## Verificación

| Comprobación | Resultado |
| :- | :- |
| Migraciones aplicadas | |
| Contenedores sanos (`make deploy`) | |
| E2E contra lo desplegado (`make deploy`) | |
| Pruebas de despliegue (`make deploy`) | |
| Bruno contra lo desplegado (`make bruno`) | |
| Alertas a los 6 minutos | |

## Señales

Valor observado, ventana de tiempo y consulta usada. Con poco tráfico, dilo: no permite sacar conclusiones.

| Señal | Valor | Umbral |
| :- | :- | :- |
| Errores 5xx | | 5 % |
| Latencia p95 | | 500 ms |
| Alertas activas | | 0 |

## Hallazgos

Formato en `knowledge/README.md`. Si no hay, "Ninguno".

## Aprendido

Qué se ha añadido a `practices/`, o "Nada nuevo".
