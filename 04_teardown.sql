BEGIN;

DELETE FROM payment;
DELETE FROM operates;

DELETE FROM invoice;
DELETE FROM service_visit;
DELETE FROM product_usage;

DELETE FROM service_job;

DELETE FROM technician_certification;
DELETE FROM supplier_product;
DELETE FROM customer_contact;
DELETE FROM customer_property;

DELETE FROM cleaning_product;
DELETE FROM supplier;
DELETE FROM machine;
DELETE FROM certification;
DELETE FROM office_coordinator;
DELETE FROM field_technician;
DELETE FROM property;
DELETE FROM customer;

ALTER TABLE customer ALTER COLUMN customer_id RESTART WITH 1;
ALTER TABLE property ALTER COLUMN property_id RESTART WITH 1;
ALTER TABLE service_job ALTER COLUMN job_id RESTART WITH 1;
ALTER TABLE cleaning_product ALTER COLUMN product_id RESTART WITH 1;
ALTER TABLE supplier ALTER COLUMN supplier_id RESTART WITH 1;
ALTER TABLE machine ALTER COLUMN machine_id RESTART WITH 1;
ALTER TABLE certification ALTER COLUMN cert_id RESTART WITH 1;
ALTER TABLE invoice ALTER COLUMN invoice_id RESTART WITH 1;
ALTER TABLE payment ALTER COLUMN payment_id RESTART WITH 1;
ALTER SEQUENCE seq_employee_employee_id RESTART WITH 1;

COMMIT;
