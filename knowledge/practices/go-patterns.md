# Patrones de Go

Los que usa este proyecto. Uno nuevo se añade cuando ya se ha necesitado, no por si acaso.

## Capas por contexto

El motivo está en el [ADR 0003](../adr/0003-estructura-ddd.md).

```text
cmd/api/main.go                configuración, dependencias, arranque y parada
cmd/migrate/main.go            aplica las migraciones y termina
internal/order/
  domain/                      Order, sus reglas y errores, y la interfaz Repository
  application/                 casos de uso
  infrastructure/http/         package orderhttp: decodifica, valida la forma, traduce errores
  infrastructure/postgres/     package orderpg: implementa Repository
    queries/orders.sql         lo que lee sqlc
    db/                        generado, no se edita
migrations/                    00001_create_orders.sql, …
```

Las dependencias apuntan hacia dentro: `infrastructure` → `application` → `domain`. Un contexto usa otro a través de su `application`, nunca de su `domain` ni de su repositorio.

Los paquetes de `infrastructure` llevan el contexto en el nombre (`orderhttp`, `orderpg`): `http` taparía a `net/http`, y swaggo usa el nombre del paquete en la documentación. Se importan con el alias escrito.

## El dominio no deja crear algo no válido

Un constructor aplica las reglas y devuelve un error del dominio. Así no hay que repetir la comprobación en cada caso de uso.

```go
func New(customer string, totalCents int64) (Order, error) {
	if customer == "" || totalCents <= 0 {
		return Order{}, ErrInvalid
	}
	return Order{Customer: customer, TotalCents: totalCents}, nil
}
```

## Interfaces donde se necesitan

La del repositorio está en `domain`, porque forma parte del modelo. Cualquier otra la declara quien la usa, con los métodos que necesita. Se devuelven tipos concretos.

## Repositorio sobre sqlc

El repositorio es el único que ve los tipos de `db/`: los convierte a los del dominio y traduce `pgx.ErrNoRows` al error del dominio.

```go
func (r *Repository) Find(ctx context.Context, id string) (domain.Order, error) {
	row, err := r.queries.FindOrder(ctx, id)
	if errors.Is(err, pgx.ErrNoRows) {
		return domain.Order{}, domain.ErrNotFound
	}
	if err != nil {
		return domain.Order{}, fmt.Errorf("find order: %w", err)
	}
	return toDomain(row), nil
}
```

## Transacciones

Un agregado se guarda entero en una transacción, dentro de su repositorio (`queries.WithTx(tx)`). Si un caso de uso tiene que cambiar varios agregados a la vez, `application` declara una interfaz para ejecutar una función dentro de una transacción, e `infrastructure/postgres` la implementa.

## Dependencias por constructor

`NewService(orders domain.Repository, clock func() time.Time) *Service`. Sin variables globales, sin `init()` y sin contenedor de inyección: `main.go` conecta las piezas a la vista.

## Errores de dominio

El dominio define sus errores (`var ErrNotFound = errors.New("order not found")`) y el handler los traduce a un código HTTP en un único sitio. Lo que no reconoce es un 500.

## Endpoints documentados

Las anotaciones de swaggo van en el handler, con los tipos de entrada y salida de `infrastructure/http`, nunca con los del dominio.

```go
// Find devuelve un pedido.
//
//	@Summary	Get an order
//	@Tags		orders
//	@Produce	json
//	@Param		id	path		string	true	"Order ID"
//	@Success	200	{object}	orderResponse
//	@Failure	404	{object}	errorResponse
//	@Router		/orders/{id} [get]
func (h *Handler) Find(w http.ResponseWriter, r *http.Request) {
```

`main.go` importa `docs` y registra `GET /swagger/` con `httpswagger.WrapHandler`.

## Petición de Bruno por endpoint

```yaml
# bruno/orders/find.yml
info:
  name: find order
  type: http
  seq: 2

http:
  method: GET
  url: "{{baseUrl}}/orders/{{orderId}}"

runtime:
  assertions:
    - expression: res.status
      operator: eq
      value: "200"
```

La petición que crea el dato va antes (`seq`) y guarda su ID con `bru.setVar("orderId", res.body.id)` en un script `after-response`. Una petición sin aserciones no comprueba nada: Bruno la da por buena aunque responda 500.

## `run` en vez de lógica en `main`

`main` llama a `run() error` y sale con código 1 si falla. Así los `defer` se ejecutan y el arranque se puede probar.

## Métricas por ruta

El patrón se fija al registrar la ruta, con lo que la etiqueta `route` nunca contiene la ruta real:

```go
handle := func(pattern string, h http.Handler) {
	labels := prometheus.Labels{"route": pattern}
	h = promhttp.InstrumentHandlerDuration(duration.MustCurryWith(labels), h)
	mux.Handle(pattern, promhttp.InstrumentHandlerCounter(requests.MustCurryWith(labels), h))
}
```
