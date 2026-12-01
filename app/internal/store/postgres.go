package store

// PostgresStore is a placeholder for transactional persistence.
// In production, use pgx/pgxpool, migrations, and explicit transaction boundaries.

type PostgresStore struct {
	DSN string
}

func NewPostgresStore(dsn string) *PostgresStore {
	return &PostgresStore{DSN: dsn}
}
