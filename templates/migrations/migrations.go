// Package migrations lleva dentro del binario las migraciones de la base de datos.
// Las usan cmd/migrate y las pruebas de integración, y sqlc lee de ellas el esquema.
package migrations

import (
	"context"
	"database/sql"
	"embed"
	"errors"
	"fmt"
	"log/slog"

	_ "github.com/jackc/pgx/v5/stdlib" // registra el driver "pgx"
	"github.com/pressly/goose/v3"
	"github.com/pressly/goose/v3/lock"
)

// No compila hasta que existe la primera migración: make migrate-new name=create_orders.
//
//go:embed *.sql
var files embed.FS

// Up aplica las migraciones pendientes, en orden.
func Up(ctx context.Context, databaseURL string) (err error) {
	if databaseURL == "" {
		return errors.New("DATABASE_URL is not set")
	}
	db, err := sql.Open("pgx", databaseURL)
	if err != nil {
		return fmt.Errorf("open database: %w", err)
	}
	defer func() { err = errors.Join(err, db.Close()) }()

	// Sin el bloqueo, dos procesos a la vez aplicarían la misma migración.
	locker, err := lock.NewPostgresSessionLocker()
	if err != nil {
		return fmt.Errorf("create session locker: %w", err)
	}
	provider, err := goose.NewProvider(goose.DialectPostgres, db, files, goose.WithSessionLocker(locker))
	if err != nil {
		return fmt.Errorf("load migrations: %w", err)
	}
	applied, err := provider.Up(ctx)
	if err != nil {
		return fmt.Errorf("apply migrations: %w", err)
	}
	for _, result := range applied {
		slog.InfoContext(ctx, "migration applied", "file", result.Source.Path, "duration", result.Duration)
	}
	return nil
}
