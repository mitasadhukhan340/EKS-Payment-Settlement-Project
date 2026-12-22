package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
	"strconv"
	"time"
)

func env(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}

func burn(d time.Duration) {
	end := time.Now().Add(d)
	for time.Now().Before(end) {
	}
}

func main() {
	name := env("SERVICE_NAME", "payment-api")
	burnMs, _ := strconv.Atoi(env("BURN_MS", "20"))

	mux := http.NewServeMux()
	mux.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		w.Write([]byte("ok"))
	})
	mux.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		burn(time.Duration(burnMs) * time.Millisecond)
		json.NewEncoder(w).Encode(map[string]any{
			"service":         name,
			"status":          "settled",
			"db_password_set": os.Getenv("DB_PASSWORD") != "",
		})
	})

	addr := ":" + env("PORT", "8080")
	log.Printf("%s listening on %s", name, addr)
	log.Fatal(http.ListenAndServe(addr, mux))
}
//hello hi// ci test
