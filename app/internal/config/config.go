package config

import "os"

type Config struct {
	AppEnv       string
	Port         string
	DBHost       string
	DBName       string
	RedisAddr    string
	KafkaBrokers string
	OSSBucket    string
}

func Load() Config {
	return Config{
		AppEnv:       getenv("APP_ENV", "dev"),
		Port:         getenv("PORT", "8080"),
		DBHost:       os.Getenv("DB_HOST"),
		DBName:       os.Getenv("DB_NAME"),
		RedisAddr:    os.Getenv("REDIS_ADDR"),
		KafkaBrokers: os.Getenv("KAFKA_BROKERS"),
		OSSBucket:    os.Getenv("OSS_BUCKET"),
	}
}

func getenv(key, fallback string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return fallback
}
