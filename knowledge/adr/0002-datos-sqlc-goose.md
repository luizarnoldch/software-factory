# ADR 0002: acceso a datos con PostgreSQL 18, sqlc y goose

- **Estado:** aceptado
- **Fecha:** 2026-12-22
- **PRD:** ninguno; es la base del proyecto

## Contexto

El ADR 0001 dejó el SQL escrito a mano sobre `pgx` y aplazó la herramienta de migraciones. Con dos harness escribiendo código, el mapeo de filas a mano se repite en cada consulta y sus errores solo se ven al ejecutarla.

## Decisión

- **PostgreSQL 18 o posterior.** Las claves primarias son `uuid` con `DEFAULT uuidv7()`.
- **sqlc 1.31.1** genera el código de acceso a partir de SQL, sobre `pgx/v5`. Las consultas están en `internal/<contexto>/infrastructure/postgres/queries/` y el código generado, en `db/`, a su lado.
- **El esquema que lee sqlc es `migrations/`.** No hay un segundo archivo de esquema que mantener.
- **goose 3.30.2, como librería.** Las migraciones son SQL, numeradas, solo hacia delante, y van dentro del binario `cmd/migrate`.
- **En Compose, el servicio `migrate` termina antes de que arranque la API.** Si una migración falla, la versión nueva no arranca.
- **El código generado se guarda en git** y no se edita a mano. `make generate-check` falla si no corresponde a sus fuentes.

## Alternativas

- **`pgx` con SQL a mano:** lo que había. Una dependencia menos, pero el mapeo se escribe y se revisa en cada consulta.
- **GORM u otro ORM:** descartado ya en el ADR 0001.
- **Migrar al arrancar la API:** un servicio menos, pero una migración lenta parecería un arranque fallido y no se sabría cuál de las dos cosas falló.
- **No guardar el código generado:** el diff sería menor, pero compilar exigiría tener sqlc en cada máquina y en la imagen de Docker.

## Consecuencias

- Un error en una consulta o en el nombre de una columna aparece al generar, no en producción.
- sqlc 1.31.1 no entiende toda la sintaxis de PostgreSQL 18: rechaza las columnas `VIRTUAL` y `RETURNING old.…, new.…`. `uuidv7()` sí funciona.
- Sin migraciones de vuelta atrás, cada una tiene que funcionar con la versión anterior del código.
- Se revisa si hacen falta consultas dinámicas que sqlc no pueda expresar.
