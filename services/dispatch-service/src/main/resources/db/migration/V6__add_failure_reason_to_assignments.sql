-- Why a delivery failed, as the courier entered it, so dispatchers can follow up (finished deliveries view)
ALTER TABLE assignments ADD COLUMN failure_reason VARCHAR(500);

CREATE INDEX idx_assignments_finished ON assignments (status, updated_at);
