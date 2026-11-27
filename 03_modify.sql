-- this is just simple update statement
-- it updates the certificates that are near expiration
-- it affected 1 row
UPDATE technician_certification
SET date_expiry = (date_expiry + INTERVAL '1 year')::DATE
WHERE date_expiry BETWEEN DATE '2026-11-01' AND DATE '2026-12-31';

-- this implements the rule 36 because total amount will be
-- adjusted correctly on the next read according to this new amount
-- it affected 2 rows
UPDATE service_job
SET labour = ROUND(labour * 1.10, 2)
WHERE status = 'Booked';

-- this is an update with join AND subquery
-- AND also derives value from another table
-- it affected 1 row
UPDATE invoice AS i
SET amount = j.total
FROM service_job AS j
WHERE
    j.job_id = i.job_id
    AND j.status = 'Booked'
    AND j.total > 0
    AND i.amount <> j.total
    AND NOT EXISTS (
        SELECT 1
        FROM invoice x
        WHERE
            x.job_id = i.job_id
            AND x.invoice_id <> i.invoice_id
    );

-- this is another update with subquery
-- it affected 2 rows
UPDATE service_job
SET status = 'Completed'
WHERE
    status = 'Underway'
    AND job_id IN (
        SELECT v.job_id
        FROM service_visit v
        GROUP BY v.job_id
        HAVING MAX(v.finish_time) <= TIMESTAMP '2026-11-23 00:00:00'
    );

-- this one uses subquery and implements the rule 47
-- it affected two rows
UPDATE operates
SET
    machine_id = (
        SELECT m.machine_id FROM machine m
        WHERE m.serial_number = 'BC-EX-24006'
    )
WHERE employee_id = (
    SELECT t.employee_id FROM field_technician t
    WHERE t.name = 'Rustam Akbarov'
);


-- this update statement failed and rightfully so because it would make the amount of payment 
-- more than required by the invoice and this is desired behavior because business needs to prevent a customer 
-- paying more than required 
-- the exact error message outputted by the pgadmin is as follows:
-- ERROR:  Payments on invoice 1 would total 1.10, above the invoice amount 0.85
--CONTEXT:  PL/pgSQL function fn_payment_within_invoice_amount() line 20 at RAISE 
--SQL state: 23514
UPDATE payment SET amount = 0.90
WHERE payment_id = 1;

-- this insert is correctly refused by the dbms and it is expected since
-- this would violate the business which requires the customer booking the job for the property must be linked
-- to the property they are booking for and prevents unrelated customers booking for unrelated properties
-- the exact error message outputted by the pgadmin is as follows:
--ERROR:  insert or update on table "service_job" violates foreign key constraint "fk_service_job_customer_id_property_id"
-- Key (customer_id, property_id)=(2, 1) is not present in table "customer_property". 
-- SQL state: 23503
--Detail: Key (customer_id, property_id)=(2, 1) is not present in table "customer_property".
INSERT INTO service_job (customer_id, property_id, booking_date, status, labour, materials, discount)
VALUES (2, 1, DATE '2026-11-24', 'Booked', 0.20, 0.10, 0.00);
