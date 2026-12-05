-- The courier's reason when a merchant order's delivery failed, copied from ParcelStatusChanged
ALTER TABLE merchant_orders ADD COLUMN failure_reason VARCHAR(500);
