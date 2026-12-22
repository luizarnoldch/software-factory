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
- La entrada se valida en el handler, antes de llegar al servicio.
- Con SIGTERM, el servidor deja de aceptar peticiones y termina las que tiene (`Shutdown` con límite de tiempo).

## Datos

- Consultas parametrizadas. Nunca SQL por concatenación.
- La transacción la decide el servicio, que es quien sabe qué debe ocurrir a la vez.
- `defer rows.Close()` y comprobar `rows.Err()` después del bucle.
- Una migración ya aplicada no se edita: se añade otra. Debe funcionar con la versión anterior del código.

## Logs y métricas

- `slog` con atributos, no con texto formateado: `slog.ErrorContext(ctx, "load order", "order_id", id, "err", err)`.
- Nunca credenciales ni datos personales.
- Las etiquetas de las métricas tienen pocos valores posibles. Un ID de usuario no es una etiqueta.

## Pruebas

- De tabla, con `t.Run`, cuando los casos comparten forma.
- Las de integración usan un PostgreSQL real, no un doble del repositorio, y llevan la etiqueta `integration`.
- Con `-race` siempre. Sin `time.Sleep` para esperar un resultado: se consulta hasta un límite de tiempo.
- Las e2e crean los datos que necesitan y no dependen del orden ni de lo que ya hubiera.

## Aprendido en Review

Entradas nuevas, con enlace a la revisión de la que salen.
