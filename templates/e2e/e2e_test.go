//go:build e2e

// Package e2e prueba el servicio desde fuera, por HTTP y sin importar su código.
// Cada PRD añade su archivo (prd_0001_test.go) con una prueba por criterio de
// aceptación: TestPRD0001_CA1_CreatesOrder.
package e2e

import (
	"io"
	"net/http"
	"os"
	"strings"
	"testing"
	"time"
)

var client = &http.Client{Timeout: 10 * time.Second}

// envURL falla en vez de omitir la prueba: una suite omitida parece en verde.
func envURL(t *testing.T, name string) string {
	t.Helper()
	value := strings.TrimRight(os.Getenv(name), "/")
	if value == "" {
		t.Fatalf("%s is not set", name)
	}
	return value
}

func get(t *testing.T, url string) (status int, body []byte) {
	t.Helper()
	req, err := http.NewRequestWithContext(t.Context(), http.MethodGet, url, nil)
	if err != nil {
		t.Fatalf("build request: %v", err)
	}
	resp, err := client.Do(req)
	if err != nil {
		t.Fatalf("GET %s: %v", url, err)
	}
	defer func() { _ = resp.Body.Close() }()
	body, err = io.ReadAll(resp.Body)
	if err != nil {
		t.Fatalf("read GET %s: %v", url, err)
	}
	return resp.StatusCode, body
}

func TestServiceIsHealthy(t *testing.T) {
	base := envURL(t, "E2E_BASE_URL")
	for _, path := range []string{"/healthz", "/readyz"} {
		t.Run(path, func(t *testing.T) {
			if status, _ := get(t, base+path); status != http.StatusOK {
				t.Errorf("GET %s = %d, want 200", path, status)
			}
		})
	}
}

func TestAPIDocsAreServed(t *testing.T) {
	url := envURL(t, "E2E_BASE_URL") + "/swagger/doc.json"
	if status, _ := get(t, url); status != http.StatusOK {
		t.Errorf("GET %s = %d, want 200", url, status)
	}
}
