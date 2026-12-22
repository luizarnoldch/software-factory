//go:build e2e && deploy

package e2e

import (
	"encoding/json"
	"net/http"
	"net/url"
	"strconv"
	"testing"
	"time"
)

// query devuelve el primer valor de una consulta instantánea, o 0 si no hay series.
func query(t *testing.T, promQL string) float64 {
	t.Helper()
	status, body := get(t, envURL(t, "PROMETHEUS_URL")+"/api/v1/query?query="+url.QueryEscape(promQL))
	var result struct {
		Status string
		Data   struct {
			Result []struct{ Value [2]any }
		}
	}
	if err := json.Unmarshal(body, &result); err != nil {
		t.Fatalf("decode Prometheus response: %v", err)
	}
	if result.Status != "success" {
		t.Fatalf("query %q: status %q (HTTP %d)", promQL, result.Status, status)
	}
	if len(result.Data.Result) == 0 {
		return 0
	}
	text, _ := result.Data.Result[0].Value[1].(string)
	value, err := strconv.ParseFloat(text, 64)
	if err != nil {
		t.Fatalf("parse %q: %v", text, err)
	}
	return value
}

// eventually espera a que Prometheus recoja las métricas, que lee cada 5 segundos.
func eventually(t *testing.T, what string, ok func() bool) {
	t.Helper()
	deadline := time.After(30 * time.Second)
	tick := time.NewTicker(time.Second)
	defer tick.Stop()
	for !ok() {
		select {
		case <-deadline:
			t.Fatalf("timed out waiting for %s", what)
		case <-tick.C:
		}
	}
}

func TestPrometheusScrapesApp(t *testing.T) {
	eventually(t, `up{job="app"} == 1`, func() bool { return query(t, `up{job="app"}`) == 1 })
}

func TestRequestsAreCounted(t *testing.T) {
	const metric = `sum(http_requests_total{job="app", route="GET /healthz", code="200"})`
	base := envURL(t, "E2E_BASE_URL")
	before := query(t, metric)
	get(t, base+"/healthz")
	eventually(t, "the request to be counted", func() bool { return query(t, metric) > before })
}

func TestNoAlertsAreFiring(t *testing.T) {
	if firing := query(t, `count(ALERTS{alertstate="firing"})`); firing != 0 {
		t.Errorf("%v alerts firing, want 0; see %s/alerts", firing, envURL(t, "PROMETHEUS_URL"))
	}
}

func TestGrafanaIsHealthy(t *testing.T) {
	if status, _ := get(t, envURL(t, "GRAFANA_URL")+"/api/health"); status != http.StatusOK {
		t.Errorf("GET /api/health = %d, want 200", status)
	}
}
