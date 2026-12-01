package handler

import (
	"encoding/json"
	"net/http"

	"github.com/example/aliyun-tf-fintech/app/internal/config"
)

func Healthz(w http.ResponseWriter, _ *http.Request) {
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(map[string]string{"status": "ok"})
}

func Readyz(cfg config.Config) http.Handler {
	return http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		// Reference skeleton: wire real dependency checks (DB ping, Kafka metadata, Redis ping).
		ready := cfg.DBHost != "" && cfg.KafkaBrokers != ""
		status := "ok"
		code := http.StatusOK
		if !ready {
			status = "degraded"
			code = http.StatusServiceUnavailable
		}
		w.Header().Set("Content-Type", "application/json")
		w.WriteHeader(code)
		_ = json.NewEncoder(w).Encode(map[string]any{
			"status":          status,
			"dbConfigured":    cfg.DBHost != "",
			"kafkaConfigured": cfg.KafkaBrokers != "",
			"redisConfigured": cfg.RedisAddr != "",
		})
	})
}
