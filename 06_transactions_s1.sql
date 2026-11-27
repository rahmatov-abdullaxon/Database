-- making session identifiable in future error reports
SET application_name = 'Task10_Session_1';
-- making timeout impossible to push until deadlock
SET lock_timeout = 0;

--inspecting starting values
SELECT
    job_id,
    labour,
    materials,
    discount,
    total
FROM service_job
WHERE job_id = 13;
-- job_id 13, labour 0.30, materials 0.15, discount 0.05, total 0.40

SELECT
    supplier_id,
    product_id,
    price
FROM supplier_product
WHERE
    supplier_id = 2
    AND product_id IN (1, 2, 12)
ORDER BY product_id;
-- all exist and price: 0.16, 0.20, 0.15

-- always reset values to allow to use the script for demo multiple times
UPDATE service_job
SET labour = 0.30
WHERE job_id = 13;

UPDATE supplier_product
SET
    price = CASE product_id
        WHEN 1 THEN 0.14
        WHEN 2 THEN 0.18
        WHEN 12 THEN 0.13
    END
WHERE
    supplier_id = 2
    AND product_id IN (1, 2, 12);

-- Confirm once again before proceeding.
SELECT
    job_id,
    labour,
    total
FROM service_job
WHERE job_id = 13;

SELECT
    product_id,
    price
FROM supplier_product
WHERE
    supplier_id = 2
    AND product_id IN (1, 2, 12)
ORDER BY product_id;


/*
LOST UPDATE

Labour for Job 13 is 0.30 T1 tries to make it 0.40
and T2 also reads 0.30 and makes it 0.35 and commits and T1 resumes
and makes it 0.40 anyway losing T2 update
*/

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT labour
FROM service_job
WHERE job_id = 13;

UPDATE service_job
SET labour = 0.40
WHERE job_id = 13;

COMMIT;

SELECT labour
FROM service_job
WHERE job_id = 13;


/*
INCONSISTENT ANALYSIS

P1 pre update and P12 post update values are mixed up */

BEGIN ISOLATION LEVEL READ COMMITTED;

UPDATE supplier_product
SET price = 0.12
WHERE supplier_id = 2 AND product_id = 1;

UPDATE supplier_product
SET price = 0.15
WHERE supplier_id = 2 AND product_id = 12;

SELECT SUM(price) AS writer_total
FROM supplier_product
WHERE
    supplier_id = 2
    AND product_id IN (1, 2, 12);
-- 0.45

COMMIT;

SELECT
    product_id,
    price
FROM supplier_product
WHERE
    supplier_id = 2
    AND product_id IN (1, 2, 12)
ORDER BY product_id;

SELECT SUM(price) AS actual_committed_total
FROM supplier_product
WHERE
    supplier_id = 2
    AND product_id IN (1, 2, 12);
-- 0.45


/*
DIRTY-READ

this is pretty much impossible in postgres because dbms does not allow that
regardless this is one attempt
*/

UPDATE supplier_product
SET price = 0.14
WHERE supplier_id = 2 AND product_id = 1;

BEGIN;

UPDATE supplier_product
SET price = 0.99
WHERE supplier_id = 2 AND product_id = 1;

ROLLBACK;

SELECT price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;


/*
NON-REPEATABLE READ SUBSTITUTE

Basically reading the same value inside the same transaction returns different values because
another concurrent transaction has already modified in the meantime.
*/

BEGIN;

UPDATE supplier_product
SET price = 0.16
WHERE supplier_id = 2 AND product_id = 1;

COMMIT;


/*  REPEATABLE READ SERIALIZATION FAILURE
Basically when snapshot values dont match the latest committed ones
dbms prevents touching newer version of values
*/

BEGIN;

UPDATE supplier_product
SET price = 0.17
WHERE supplier_id = 2 AND product_id = 1;

COMMIT;

SELECT price
FROM supplier_product
WHERE supplier_id = 2 AND product_id = 1;
-- 0.17


/*
DEADLOCK
*/

BEGIN ISOLATION LEVEL READ COMMITTED;

SELECT job_id
FROM service_job
WHERE job_id = 13
FOR UPDATE;

SELECT job_id
FROM service_job
WHERE job_id = 14
FOR UPDATE;

COMMIT
