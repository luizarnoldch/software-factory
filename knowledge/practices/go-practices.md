# Buenas prácticas de Go

Lo que Review comprueba. Una regla por línea y con su motivo cuando no sea evidente. Lo que ya detectan `gofmt`, `go vet` o el linter no se repite aquí.

## Errores

- Se envuelven con contexto y `%w`: `fmt.Errorf("load order %s: %w", id, err)`. Se comparan con `errors.Is` y `errors.As`.
- Se registran o se devuelven, no las dos cosas: si no, el mismo error aparece varias veces en los logs.
- Al cliente le llega un mensaje genérico. El detalle interno se queda en el log.
- `panic` solo si el programa no puede arrancar.

## Contexto y concurrencia

- `context.Context` es el primer parámetro de todo lo que haga E/S. No se guarda en structs.
- Quien lanza una goroutine sabe cómo termina y espera a que acabe.
- Las llamadas externas tienen siempre un límite de tiempo.

## HTTP

- `http.Server` lleva `ReadHeaderTimeout`, `ReadTimeout`, `WriteTimeout` e `IdleTimeout`. Los valores por defecto no ponen límite.
- El cuerpo de la petición se limita con `http.MaxBytesReader`.
- El handler valida la forma de la entrada (JSON, tipos, tamaños); las reglas de negocio las valida el dominio.
- Cada endpoint tiene sus anotaciones de swaggo, con todos los códigos que devuelve, y su petición en `bruno/`.
- Con SIGTERM, el servidor deja de aceptar peticiones y termina las que tiene (`Shutdown` con límite de tiempo).

## Datos

- Las consultas van en `queries/` y pasan por sqlc. Nunca SQL por concatenación.
- Los tipos de `db/` no salen de `infrastructure/postgres`.
- Un `uuid` llega a Go como `string`. Si el ID de la ruta no es un UUID, PostgreSQL responde con el error `22P02`: se trata como no encontrado, no como un 500.
- El código generado no se edita. Después de cambiar una consulta, una migración o una anotación: `make generate`.
- Se listan las columnas que se usan. `SELECT *` solo si hacen falta todas.
- Una migración ya aplicada no se edita: se añade otra. Debe funcionar con la versión anterior del código.
- Las migraciones solo llevan `-- +goose Up`: para deshacer un cambio se añade otra. Funciones y triggers van entre `-- +goose StatementBegin` y `-- +goose StatementEnd`, porque goose separa por `;`.
- sqlc 1.31.1 no admite columnas `VIRTUAL` ni `RETURNING old.…, new.…` de PostgreSQL 18, ni siquiera en las migraciones, que también lee. `uuidv7()` sí.

## Logs y métricas

- `slog` con atributos, no con texto formateado: `slog.ErrorContext(ctx, "load order", "order_id", id, "err", err)`.
- Nunca credenciales ni datos personales.
- Las etiquetas de las métricas tienen pocos valores posibles. Un ID de usuario no es una etiqueta.

## Pruebas

- De tabla, con `t.Run`, cuando los casos comparten forma.
- Las de `domain` y `application` no necesitan base de datos: el repositorio se sustituye por un doble en memoria.
- Las de `infrastructure/postgres` son de integración: usan un PostgreSQL real y llevan la etiqueta `integration`.
- Con `-race` siempre. Sin `time.Sleep` para esperar un resultado: se consulta hasta un límite de tiempo.
- Las e2e crean los datos que necesitan y no dependen del orden ni de lo que ya hubiera.

## Aprendido en Review y en producción

Entradas nuevas, con enlace al informe de `reviews/` o `monitoring/` del que salen.
