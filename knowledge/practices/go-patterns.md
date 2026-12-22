# Patrones de Go

Los que usa este proyecto. Uno nuevo se añade cuando ya se ha necesitado, no por si acaso.

## Capas por dominio

```text
cmd/api/main.go          configuración, dependencias, arranque y parada
internal/order/
  handler.go             HTTP: decodifica, valida, llama al servicio, traduce errores
  service.go             reglas de negocio y transacciones; no conoce HTTP ni SQL
  repository.go          SQL; devuelve tipos del dominio
```

Las dependencias van en un solo sentido: handler → service → repository. Un dominio usa otro a través de su servicio, nunca de su repositorio.

## Interfaces donde se consumen

La interfaz la declara quien la usa, con los métodos que necesita. Se devuelven tipos concretos.

```go
// En service.go
type orderStore interface {
	Find(ctx context.Context, id string) (Order, error)
}
```

## Dependencias por constructor

`NewService(store orderStore, clock func() time.Time) *Service`. Sin variables globales, sin `init()` y sin contenedor de inyección: `main.go` conecta las piezas a la vista.

## Errores de dominio

El dominio define sus errores (`var ErrNotFound = errors.New("order not found")`) y el handler los traduce a un código HTTP en un único sitio. Lo que no reconoce es un 500.

## `run` en vez de lógica en `main`

`main` llama a `run(ctx) error` y sale con código 1 si falla. Así los `defer` se ejecutan y el arranque se puede probar.

## Métricas por ruta

El patrón se fija al registrar la ruta, con lo que la etiqueta `route` nunca contiene la ruta real:

```go
handle := func(pattern string, h http.Handler) {
	labels := prometheus.Labels{"route": pattern}
	h = promhttp.InstrumentHandlerDuration(duration.MustCurryWith(labels), h)
	mux.Handle(pattern, promhttp.InstrumentHandlerCounter(requests.MustCurryWith(labels), h))
}
```
