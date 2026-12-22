# ADR 0004: documentación de la API con swaggo y cliente HTTP con Bruno

- **Estado:** aceptado
- **Fecha:** 2026-12-22
- **PRD:** ninguno; es la base del proyecto

## Contexto

Quien use la API necesita saber qué ofrece y poder probarla. Escrita aparte del código, esa información se queda vieja.

## Decisión

- **swag 1.16.6** genera la documentación (Swagger 2.0) en `docs/` a partir de anotaciones en los handlers. Se guarda en git, como el código de sqlc.
- **El servicio la sirve en `GET /swagger/`**, con `github.com/swaggo/http-swagger/v2`. Se suma al contrato del ADR 0001, y un e2e lo comprueba.
- **Bruno** guarda en `bruno/` una petición por endpoint, en formato OpenCollection YAML, con al menos una aserción sobre el estado.
- **La colección se ejecuta en Review y en Deploy,** con la imagen `usebruno/cli:4.4.0` dentro de la red de Compose. Así no se queda vieja.
- **Los criterios de aceptación los prueban los e2e en Go, no Bruno.** La colección es para explorar la API y comprobar que cada endpoint responde.

## Alternativas

- **swag v2 (OpenAPI 3.1):** sigue en versión candidata (`v2.0.0-rc6`).
- **Escribir primero la especificación y generar el servidor:** el contrato manda sobre el código, pero añade otro generador y otra forma de escribir handlers.
- **Postman:** la colección vive en una cuenta y no en el repositorio.
- **Bruno en lugar de los e2e en Go:** una suite menos, pero preparar datos y esperar resultados es más limitado que en Go.

## Consecuencias

- Un endpoint nuevo son cuatro cosas: handler, anotaciones, petición de Bruno y e2e.
- Swagger 2.0 no expresa todo lo de OpenAPI 3, como varios tipos posibles para un mismo campo.
- Cualquiera que llegue al puerto de la API ve su documentación. Se revisa antes de publicarla en internet.
- Se revisa cuando swag v2 tenga versión estable.
