package messaging

// KafkaPublisher is a placeholder for async event publishing.
// For fintech workloads, pair this with a transactional outbox in PostgreSQL.

type KafkaPublisher struct {
	Brokers string
}

func NewKafkaPublisher(brokers string) *KafkaPublisher {
	return &KafkaPublisher{Brokers: brokers}
}
